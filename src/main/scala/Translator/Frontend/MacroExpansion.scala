package Translator.Frontend

import Grammar.TVLParser
import Grammar.TVLParser.*
import Translator.Frontend.FrontendException.{InlinedToken, fail, position}
import org.antlr.v4.runtime.*
import org.antlr.v4.runtime.tree.{ParseTree, TerminalNode}

import scala.collection.mutable
import scala.jdk.CollectionConverters.*

/** Expands TVL macros and actor families into Core-TVL before IR generation
  *
  * 1. Read the original parse tree, register specializations and select the common or specialized body for each member
  * 2. Emit ordinary TVL tokens for the selected bodies and specifications, copying source positions
  *    and substituting concrete identifiers for indexed references
  * 3. Pass the token stream directly to the ANTLR parser to build the new parse tree that ASTVisitor uses to generate IR
  */
object MacroExpansion {
  // Count calls and block copies across the entire module, including nested ranges
  private val MaxBlockCopies = 100_000

  def expand(tree: ProgramContext, tokens: CommonTokenStream): ProgramContext =
    new Expansion(tree, tokens).run()

  private[Frontend] def ranged(slot: Index_slotContext): Boolean =
    slot != null && (slot.binder != null || slot.index_expr().size() == 2)

  private def indexValue(name: NameContext, bindings: Map[String, BigInt]): BigInt =
    bindings.getOrElse(name.getText, fail(name.getStart, s"unbound index '${name.getText}'"))

  def evaluate(expr: Index_exprContext, bindings: Map[String, BigInt] = Map.empty): BigInt = {
    def unary(u: Index_unaryContext): BigInt =
      if u.NUMBER() != null then BigInt(u.NUMBER().getText)
      else if u.name() != null then indexValue(u.name(), bindings)
      else if u.index_expr() != null then evaluate(u.index_expr(), bindings)
      else if u.getStart.getText == "-" then -unary(u.index_unary())
      else unary(u.index_unary())

    def product(p: Index_productContext): BigInt = {
      val factors = p.index_unary().asScala
      factors.indices.drop(1).foldLeft(unary(factors.head)) { (value, n) =>
        val rhs = unary(factors(n))
        val op = p.getChild(2 * n - 1).asInstanceOf[TerminalNode].getSymbol
        op.getText match
          case "*" => value * rhs
          case _ if rhs == 0 => fail(op, "division or remainder by zero")
          case "/" => value / rhs
          case _ => value % rhs
      }
    }

    val sum = expr.index_sum()
    val terms = sum.index_product().asScala
    terms.indices.drop(1).foldLeft(product(terms.head)) { (value, n) =>
      val rhs = product(terms(n))
      if sum.getChild(2 * n - 1).getText == "+" then value + rhs else value - rhs
    }
  }

  private case class Bounds(lo: BigInt, hi: BigInt) {
    def contains(i: BigInt): Boolean = lo <= i && i <= hi
    def size: BigInt = (hi - lo + 1).max(0)
    def values: Iterator[BigInt] = Iterator.iterate(lo)(_ + 1).takeWhile(_ <= hi)
    override def toString: String = s"$lo..$hi"
  }

  private def evaluateBounds(lo: Index_exprContext, hi: Index_exprContext, bindings: Map[String, BigInt] = Map.empty): Bounds = {
    val bounds = Bounds(evaluate(lo, bindings), evaluate(hi, bindings))
    if bounds.lo < 0 || bounds.hi < 0 then fail(lo.getStart, s"range $bounds requires nonnegative bounds")
    bounds
  }

  private case class Family(name: String, binder: String, bounds: Bounds, cyclic: Boolean)
  private case class CallSite(call: Macro_callContext, callerIndices: Map[String, BigInt]) {
    def describe(locals: Map[String, BigInt] = Map.empty): String = {
      def indices(values: Map[String, BigInt], prefix: String): String =
        values.toList.sortBy(_._1).map { (name, value) => s", $prefix$name=$value" }.mkString
      s" (macro '${call.name().getText}' called at ${position(call.getStart)}" +
        indices(callerIndices, "caller ") + indices(locals, "local ") + ")"
    }
  }

  private case class Scope(actor: String = "", family: Option[Family] = None,
                           bindings: Map[String, BigInt] = Map.empty, labelPath: List[BigInt] = Nil,
                           references: Map[String, String] = Map.empty, call: Option[CallSite] = None) {
    def atCopy(position: Int): Scope = copy(labelPath = labelPath :+ BigInt(position))
  }
  private case class Binding(name: String, bounds: Bounds)

  private class Expansion(tree: ProgramContext, tokens: CommonTokenStream) {
    private val validation = new MacroValidation(tree.module_def())
    private val declarations = tree.module_def().actor_def().asScala.toList
    private val declared = mutable.Set.empty[String]
    private val families = mutable.Map.empty[String, Family]
    private val aliases = mutable.Map.empty[String, String]
    private val replacements = mutable.Map.empty[(String, BigInt), Actor_defContext]
    private val labels = mutable.Map.empty[String, mutable.LinkedHashSet[(String, List[BigInt])]]
    private val indexedLabels = mutable.Map.empty[String, Set[String]]
    private val output = new java.util.ArrayList[Token]()
    private var blockCopies = BigInt(0)

    private def reserve(name: String, origin: Token): Unit =
      if !declared.add(name) then fail(origin, s"duplicate actor, family, or instance name '$name'")

    private def registerDeclarations(): Unit = {
      declarations.filter(_.INSTANCE() == null).foreach { d =>
        val ref = d.actor_name()
        val name = ref.name().getText
        reserve(name, ref.getStart)
        if ref.index_slot() != null then fail(ref.getStart, "an actor declaration requires a plain name")
        Option(d.family_range()).foreach { r =>
          val bounds = evaluateBounds(r.index_expr(0), r.index_expr(1))
          val cyclic = r.CYCLIC() != null
          if bounds.lo > bounds.hi then fail(r.getStart, s"empty index range $bounds for family $name")
          families(name) = Family(name, r.name().getText, bounds, cyclic)
        }
      }
      declarations.filter(_.INSTANCE() != null).foreach { d =>
        val alias = d.alias.getText
        reserve(alias, d.alias.getStart)
        val ref = d.actor_name()
        val f = family(ref.name())
        val slot = ref.index_slot()
        if slot == null then fail(ref.getStart, "specialization requires one concrete family index")
        val index = scalar(slot, Scope())
        checkIndex(f, index, ref.getStart)
        if replacements.put(f.name -> index, d).isDefined then
          fail(ref.getStart, s"duplicate specialization of ${f.name}[$index]")
        aliases(alias) = Mangling.actor(f.name, index)
      }
    }

    // Copy tokens to preserve their source positions, including those of generated identifiers
    // CommonTokenStream assigns fresh token indices to the copies
    private def emit(token: Token): Unit = output.add(new CommonToken(token))
    private def emitAs(token: Token, kind: Int, text: String): Unit = {
      val copy = new CommonToken(token)
      copy.setType(kind)
      copy.setText(text)
      output.add(copy)
    }
    private def emitName(token: Token, name: String): Unit = emitAs(token, TVLParser.IDENTIFIER, name)
    private def emitRange(start: Int, end: Int): Unit =
      for i <- start until end do emit(tokens.get(i))

    def run(): ProgramContext = {
      registerDeclarations()
      val module = tree.module_def()
      val headerEnd = module.import_def().asScala.lastOption.map(_.getStop).getOrElse(module.module_name().getStop)
      emitRange(module.getStart.getTokenIndex, headerEnd.getTokenIndex + 1)
      declarations.filter(_.INSTANCE() == null).foreach { d =>
        val name = d.actor_name().name().getText
        families.get(name) match
          case None => emitActor(d, Scope(actor = Mangling.literal(name)), d)
          case Some(f) =>
            f.bounds.values.foreach { i =>
              val scope = Scope(Mangling.actor(name, i), Some(f), Map(f.binder -> i))
              emitActor(d, scope, replacements.getOrElse(name -> i, d))
            }
      }
      module.spec_def().asScala.foreach(emitSpec)
      emit(tree.EOF().getSymbol)
      FrontendPipeline.parse(new CommonTokenStream(new ListTokenSource(output)))
    }

    private def emitActor(decl: Actor_defContext, scope: Scope, selected: Actor_defContext): Unit = {
      labels(scope.actor) = mutable.LinkedHashSet.empty
      emitAs(decl.getStart, TVLParser.ACTOR, "actor")
      emitName(decl.actor_name().getStart, scope.actor)
      try
        if decl.actor_list() != null then
          emit(decl.INTERACTS().getSymbol)
          emit(decl.WITH().getSymbol)
          visit(decl.actor_list(), scope)
        // The family index is in scope only in the common body
        val bodyScope = if selected eq decl then scope else Scope(actor = scope.actor)
        indexedLabels(scope.actor) = validation.checkActor(selected.block(), bodyScope.bindings.keySet)
        visit(selected.block(), bodyScope)
      catch case e: FrontendException =>
        throw new FrontendException(s"${e.getMessage} (in actor ${Mangling.display(scope.actor)})")
    }

    private def family(ref: NameContext): Family = {
      val name = ref.getText
      families.getOrElse(name, fail(ref.getStart, s"unknown actor family '$name'"))
    }
    private def checkIndex(f: Family, i: BigInt, origin: Token): Unit =
      if !f.bounds.contains(i) then fail(origin, s"${f.name}[$i] outside family bounds ${f.bounds}")

    private def scalar(slot: Index_slotContext, scope: Scope): BigInt = {
      if ranged(slot) then fail(slot.getStart, "expected a single integer index in this position")
      evaluate(slot.index_expr(0), scope.bindings)
    }

    private def bareActor(name: String, origin: Token): String = {
      if families.contains(name) then fail(origin, s"family '$name' requires an index")
      aliases.getOrElse(name, Mangling.literal(name))
    }

    private def actorName(ref: Actor_nameContext, scope: Scope): String =
      actorName(ref.name(), Option(ref.index_slot()).map(scalar(_, scope)), scope)

    private def actorName(name: NameContext, index: Option[BigInt], scope: Scope): String = index match {
      case None => scope.references.getOrElse(name.getText, bareActor(name.getText, name.getStart))
      case Some(raw) =>
        val f = family(name)
        val i = if f.cyclic && scope.family.contains(f) then
          f.bounds.lo + (raw - f.bounds.lo).mod(f.bounds.hi - f.bounds.lo + 1)
        else
          checkIndex(f, raw, name.getStart)
          raw
        Mangling.actor(f.name, i)
    }

    private def message(ref: Msg_nameContext, scope: Scope): String =
      message(ref.name(), Option(ref.index_slot()).map(scalar(_, scope)), scope)

    private def message(name: NameContext, index: Option[BigInt], scope: Scope): String = index match {
      case None => scope.references.getOrElse(name.getText, Mangling.literal(name.getText))
      case Some(i) =>
        if i < 0 then fail(name.getStart, s"message ${name.getText}[$i] requires a nonnegative index")
        Mangling.message(name.getText, i)
    }

    private def range(slot: Index_slotContext, scope: Scope): Bounds = {
      if slot.index_expr().size() != 2 then fail(slot.getStart, "expected an inclusive index range lo..hi")
      evaluateBounds(slot.index_expr(0), slot.index_expr(1), scope.bindings)
    }

    private def checkRange(f: Family, bounds: Bounds, origin: Token): Unit =
      if bounds.lo <= bounds.hi then
        checkIndex(f, bounds.lo, origin)
        checkIndex(f, bounds.hi, origin)

    private def children(node: ParseTree): Iterator[ParseTree] =
      (0 until node.getChildCount).iterator.map(node.getChild)

    private def visit(node: ParseTree, scope: Scope): Unit = node match {
      case item: Block_itemContext =>
        item.label_def().asScala.foreach(emitLabel(_, scope))
        val start = output.size()
        visit(item.statement(), scope)
        if output.size() == start && item.label_def(0) != null then
          val label = item.label_def(0)
          fail(label.getStart, s"label '${label.name().getText}' has no statement after expansion")
      case call: Macro_callContext => emitCall(call, scope)
      case s: Send_stmtContext => emitTransfers(s.getStart, s.NUMBER(), s.msg_name(), s.TO(), s.actor_name(), scope)
      case r: Receive_stmtContext => emitTransfers(r.getStart, r.NUMBER(), r.msg_name(), r.FROM(), r.actor_name(), scope)
      case alts: Receive_alts_stmtContext => emitAlts(alts, scope)
      case choice: Choose_stmtContext => emitChoose(choice, scope)
      case e: Expand_stmtContext => emitExpand(e, scope)
      case r: Repeat_stmtContext if r.index_expr() != null =>
        val expr = r.index_expr()
        val count = evaluate(expr, scope.bindings)
        if count < 0 then fail(expr.getStart, s"repeat count must be nonnegative (got $count)")
        if !count.isValidInt then fail(expr.getStart, s"repeat count exceeds ${Int.MaxValue}")
        emit(r.getStart)
        emitAs(expr.getStart, TVLParser.NUMBER, count.toString)
        visit(r.block(), scope)
      case ref: Actor_nameContext => emitName(ref.getStart, actorName(ref, scope))
      case term: TerminalNode =>
        val token = term.getSymbol
        scope.call match
          case Some(site) if token.getType == TVLParser.BREAK || token.getType == TVLParser.PARALLEL =>
            output.add(new InlinedToken(token, site.describe(scope.bindings)))
          case _ => emit(token)
      case _ => children(node).foreach(visit(_, scope))
    }

    private def emitLabel(label: Label_defContext, scope: Scope): Unit = {
      val base = label.getStart.getText
      val name = Mangling.label(base, scope.labelPath)
      if !labels(scope.actor).add(base -> scope.labelPath) then
        val qualified = s"${Mangling.display(scope.actor)}.${Mangling.display(name)}"
        fail(label.getStart, s"ambiguous label $qualified")
      emitName(label.getStart, name)
      emit(label.getStop)
    }

    private def emitCall(call: Macro_callContext, caller: Scope): Unit = {
      val definition = validation.definition(call)
      val site = CallSite(call, caller.bindings)
      countCopies(call.getStart, s"macro '${call.name().getText}'", 1)
      // Resolve every argument in the original caller before entering the fresh index scope
      val indices = Map.newBuilder[String, BigInt]
      val references = Map.newBuilder[String, String]
      try
        definition.macro_param().asScala.zip(call.macro_arg().asScala).foreach { (param, arg) =>
          val id = param.name().getText
          val subscript = Option(arg.subscript).map(evaluate(_, caller.bindings))
          param.kind.getType match
            case TVLParser.IDX =>
              val value = if arg.value != null then evaluate(arg.value, caller.bindings) else indexValue(arg.name(), caller.bindings)
              indices += id -> value
            case TVLParser.ACT =>
              if !declared.contains(arg.name().getText) then fail(arg.getStart, s"unknown actor '${arg.name().getText}'")
              references += id -> actorName(arg.name(), subscript, caller)
            case TVLParser.MSG => references += id -> message(arg.name(), subscript, caller)
        }
        val scope = caller.copy(bindings = indices.result(), references = references.result(), call = Some(site))
        definition.block().block_item().asScala.foreach(visit(_, scope))
      catch case e: FrontendException =>
        throw new FrontendException(e.getMessage + site.describe(indices.result()))
    }

    private def emitTransfers(keyword: Token, count: TerminalNode, msg: Msg_nameContext, direction: TerminalNode,
                              peer: Actor_nameContext, scope: Scope): Unit = {
      val msgName = message(msg, scope)
      val slot = peer.index_slot()
      val sending = keyword.getType == TVLParser.SEND
      val peers =
        if sending && ranged(slot) then
          if slot.binder != null then fail(slot.getStart, "a send destination range has no index binder")
          val bounds = range(slot, scope)
          val f = family(peer.name())
          checkRange(f, bounds, peer.getStart)
          bounds.values.map(i => Mangling.actor(f.name, i))
        else Iterator.single(actorName(peer, scope))

      lazy val repetitions = Option(count).fold(1) { n =>
        n.getText.toIntOption.getOrElse(fail(n.getSymbol, s"message count exceeds ${Int.MaxValue}"))
      }
      if !peers.hasNext then emitAs(keyword, TVLParser.SKIP_RULE, "skip")
      peers.foreach { name =>
        if repetitions == 0 then emitAs(keyword, TVLParser.SKIP_RULE, "skip")
        else if sending && name == scope.actor then
          fail(peer.getStart, "an actor cannot send a message to itself")
        else for _ <- 0 until repetitions do
          emit(keyword)
          emitName(msg.getStart, msgName)
          emit(direction.getSymbol)
          emitName(peer.getStart, name)
      }
    }

    private def countCopies(origin: Token, kind: String, count: BigInt, detail: => String = ""): Unit = {
      blockCopies += count
      if blockCopies > MaxBlockCopies then
        fail(origin, s"$kind exceeds the limit of $MaxBlockCopies copies per module$detail")
    }

    private def blockBinding(r: Index_rangeContext, scope: Scope, kind: String): Binding = {
      val bounds = evaluateBounds(r.index_expr(0), r.index_expr(1), scope.bindings)
      countCopies(r.getStart, kind, bounds.size, s" (range $bounds adds ${bounds.size})")
      Binding(r.name().getText, bounds)
    }

    private def foreachCopy(binding: Binding, outer: Scope, kind: String)(body: (Scope, Int) => Unit): Unit = {
      binding.bounds.values.zipWithIndex.foreach { (value, offset) =>
        val scope = outer.copy(bindings = outer.bindings.updated(binding.name, value))
        try body(scope, offset + 1)
        catch case e: FrontendException =>
          throw new FrontendException(s"${e.getMessage} ($kind ${binding.name}=$value)")
      }
    }

    private def emitExpand(stmt: Expand_stmtContext, scope: Scope): Unit = {
      val binding = blockBinding(stmt.index_range(), scope, "expand")
      if binding.bounds.size == 0 then emitAs(stmt.getStart, TVLParser.SKIP_RULE, "skip")
      else
        // Splice just the statements into the enclosing block, without the braces
        val items = stmt.block().block_item().asScala
        foreachCopy(binding, scope, "expand") { (copy, position) =>
          val bodyScope = copy.atCopy(position)
          items.foreach(visit(_, bodyScope))
        }
    }

    // Both choose and receive alts count all surviving branches, but only copied blocks add a label index
    private def visitBranch(block: BlockContext, scope: Scope, number: Int, copied: Boolean): Unit = {
      val bodyScope = if copied then scope.atCopy(number) else scope
      visit(block, bodyScope)
    }

    private def emitChoose(choice: Choose_stmtContext, scope: Scope): Unit = {
      val groups = choice.choose_case().asScala.map { branch =>
        val binding = Option(branch.index_range()).map(blockBinding(_, scope, "ranged choose"))
        branch.block() -> binding
      }
      val count = groups.iterator.map { (_, binding) => binding.fold(BigInt(1))(_.bounds.size) }.sum
      if count < 2 then
        val ranges = groups.flatMap(_._2.map(_.bounds))
        val detail = if ranges.isEmpty then "" else ranges.mkString(", ranges: ", ", ", "")
        fail(choice.getStart, s"choose must have at least two alternatives after expansion (got $count$detail)")

      // Emit separators only between surviving branches, including copies of the same group
      emit(choice.getStart)
      var branchNumber = 0
      def emitBranch(block: BlockContext, branchScope: Scope, copied: Boolean): Unit = {
        branchNumber += 1
        if branchNumber > 1 then emitAs(block.getStart, TVLParser.OR, "or")
        visitBranch(block, branchScope, branchNumber, copied)
      }
      groups.foreach {
        case (block, None) => emitBranch(block, scope, copied = false)
        case (block, Some(binding)) =>
          foreachCopy(binding, scope, "choose") { (branch, _) => emitBranch(block, branch, copied = true) }
      }
    }

    private def branchBinding(slot: Index_slotContext, scope: Scope): Option[Binding] =
      Option.when(ranged(slot))(Binding(slot.binder.getText, range(slot, scope)))

    private def emitCase(header: Receive_headerContext, outer: Scope)(emitBody: (Scope, Boolean) => Unit): Unit = {
      val msg = header.msg_name()
      val src = header.actor_name()
      val msgBinding = branchBinding(msg.index_slot(), outer)
      val srcBinding = branchBinding(src.index_slot(), outer)
      srcBinding.foreach(b => checkRange(family(src.name()), b.bounds, src.getStart))
      val bindings = msgBinding.toList ++ srcBinding.toList

      def enumerate(rest: List[Binding], scope: Scope): Unit = rest match {
        case b :: tail =>
          b.bounds.values.foreach { index =>
            enumerate(tail, scope.copy(bindings = scope.bindings.updated(b.name, index)))
          }
        case Nil =>
          val token = msgBinding.map(b => Mangling.message(msg.name().getText, scope.bindings(b.name)))
            .getOrElse(message(msg, scope))
          val sender = srcBinding.map(b => Mangling.actor(src.name().getText, scope.bindings(b.name)))
            .getOrElse(actorName(src, scope))
          emitName(msg.getStart, token)
          emit(header.FROM().getSymbol)
          emitName(src.getStart, sender)
          emit(header.arrow)
          emitBody(scope, bindings.nonEmpty)
      }
      if bindings.forall(b => b.bounds.lo <= b.bounds.hi) then enumerate(bindings, outer)
    }

    private def emitAlts(alts: Receive_alts_stmtContext, scope: Scope): Unit = {
      val cases = alts.receive_case().asScala
      emit(alts.RECEIVE().getSymbol)
      emit(alts.ALTS().getSymbol)
      emit(alts.getChild(2).asInstanceOf[TerminalNode].getSymbol)
      var branchNumber = 0
      cases.foreach { group =>
        val headers = group.receive_header().asScala
        headers.foreach { header =>
          emitCase(header, scope) { (branch, hasRange) =>
            branchNumber += 1
            visitBranch(group.block(), branch, branchNumber, copied = headers.size > 1 || hasRange)
          }
        }
      }
      if branchNumber == 0 then fail(alts.getStart, "receive alts must have at least one ordinary alternative after expansion")
      Option(alts.otherwise_case()).foreach(visit(_, scope))
      emit(alts.getStop)
    }

    private def emitSpec(spec: ParseTree): Unit = spec match {
      case f: Formula_defContext =>
        val string = f.STRING().getSymbol
        val raw = string.getText
        val rewritten = try
          rewriteFormulaLabels(raw.substring(1, raw.length - 1), string)
        catch
          case e: FrontendException =>
            val msg = e.getMessage.replaceFirst("^line [0-9]+:[0-9]+: ", "")
            fail(string, msg)
        emitRange(f.getStart.getTokenIndex, string.getTokenIndex)
        emitAs(string, TVLParser.STRING, "\"" + rewritten + "\"")
        emit(f.getStop)
      case t: Template_property_defContext =>
        emitName(t.getStart, t.getStart.getText)
        emit(t.getStop)
      case t: TerminalNode => emit(t.getSymbol)
      case _ => children(spec).foreach(emitSpec)
    }

    /** Resolves actor.label references inside a quoted LTL or CTL formula
      * Family members, specialization aliases and indexed branch labels use their expanded names
      * References to standalone actors are also checked against the expanded program
      */
    private def rewriteFormulaLabels(formula: String, origin: Token): String = {
      def at(pos: Int, ch: Char): Boolean = pos < formula.length && formula(pos) == ch
      def nameStart(pos: Int): Boolean = pos < formula.length && {
        val c = formula(pos)
        c == '_' || c >= 'A' && c <= 'Z' || c >= 'a' && c <= 'z'
      }
      def nameEnd(start: Int): Int = {
        var pos = start + 1
        while pos < formula.length && (nameStart(pos) || formula(pos).isDigit) do pos += 1
        pos
      }
      def skipSpaces(start: Int): Int = {
        var pos = start
        while pos < formula.length && formula(pos).isWhitespace do pos += 1
        pos
      }

      // CTL can also use brackets, as in E[A.start U B.done]. Only evaluate a bracket as arithmetic once we know it
      // belongs to a qualified reference
      def suffix(start: Int): (Int, List[String]) = {
        var end = start
        var open = skipSpaces(end)
        val indices = List.newBuilder[String]
        while at(open, '[') do
          var close = open + 1
          var depth = 1
          while close < formula.length && depth > 0 do
            if at(close, '[') then depth += 1
            if at(close, ']') then depth -= 1
            close += 1
          if depth != 0 then throw new FrontendException("unclosed '[' in verification formula")
          indices += formula.substring(open + 1, close - 1)
          end = close
          open = skipSpaces(end)
        (end, indices.result())
      }

      val result = new StringBuilder
      var pos = 0
      while pos < formula.length do
        if !nameStart(pos) then
          result += formula(pos)
          pos += 1
        else
          val actorEnd = nameEnd(pos)
          val actor = formula.substring(pos, actorEnd)
          val (afterActor, actorIndices) = suffix(actorEnd)
          val dot = skipSpaces(afterActor)
          val labelStart = skipSpaces(dot + 1)
          if at(dot, '.') && nameStart(labelStart) then
            val labelEnd = nameEnd(labelStart)
            val (end, labelIndices) = suffix(labelEnd)
            val label = formula.substring(labelStart, labelEnd)
            val actorValues = actorIndices.map(FrontendPipeline.evaluateFormulaIndexes)
            val labelValues = labelIndices.map(FrontendPipeline.evaluateFormulaIndexes)
            result ++= resolveLabel(actor, actorValues, label, labelValues, origin)
            pos = end
          else
            result ++= actor
            pos = actorEnd
      result.result()
    }

    private def resolveLabel(actor: String, actorIndices: List[BigInt], label: String,
                             indices: List[BigInt], origin: Token): String = {
      val concrete = actorIndices match
        case Nil => bareActor(actor, origin)
        case i :: Nil =>
          val f = families.getOrElse(actor, fail(origin, s"unknown actor family '$actor'"))
          checkIndex(f, i, origin)
          Mangling.actor(actor, i)
        case _ => fail(origin, s"actor '$actor' requires a single index")
      val who = Mangling.display(concrete)
      val known = labels.getOrElse(concrete, fail(origin, s"unknown actor '$who'"))
      val encoded = Mangling.label(label, indices)
      if !(label == "ACTOR_END" && indices.isEmpty) && !known.contains(label -> indices) then
        if indices.isEmpty && indexedLabels(concrete).contains(label) then
          val detail = known.collectFirst { case (`label`, is) if is.nonEmpty =>
            s"for example $who.${Mangling.display(Mangling.label(label, is))}"
          }.getOrElse("no index values exist for this actor instance")
          fail(origin, s"label $who.$label requires indices, $detail")
        fail(origin, s"unknown label $who.${Mangling.display(encoded)}")
      s"$concrete.$encoded"
    }
  }
}
