package Translator.Frontend

import Grammar.TVLParser
import Grammar.TVLParser.*
import Translator.Frontend.FrontendException.fail
import org.antlr.v4.runtime.Token
import org.antlr.v4.runtime.tree.ParseTree

import scala.collection.mutable
import scala.jdk.CollectionConverters.*

/** Checks definitions and the structure of selected actor bodies before empty ranges disappear */
private[Frontend] final class MacroValidation(module: Module_defContext) {
  private val definitions = mutable.Map.empty[String, Macro_defContext]

  module.macro_def().asScala.foreach { definition =>
    val name = definition.name().getText
    if definitions.contains(name) then fail(definition.name().getStart, s"duplicate macro '$name'")
    definitions(name) = definition
    val parameters = mutable.Map.empty[String, Token]
    definition.macro_param().asScala.foreach { p =>
      val id = p.name().getText
      if parameters.put(id, p.kind).isDefined then fail(p.name().getStart, s"duplicate parameter '$id' in macro '$name'")
    }
    val body = definition.block()
    if body.block_item().isEmpty then fail(body.getStart, s"macro '$name' requires a nonempty body")
    inspect(body, Set.empty, Some(parameters.toMap))
  }

  def definition(call: Macro_callContext): Macro_defContext = {
    val name = call.name().getText
    definitions.getOrElse(name, fail(call.getStart, s"unknown macro '$name'"))
  }

  private def checkCall(call: Macro_callContext): Unit = {
    val name = call.name().getText
    val params = definition(call).macro_param().asScala
    val args = call.macro_arg().asScala
    if args.size != params.size then
      fail(call.getStart, s"macro '$name' expects ${params.size} arguments, got ${args.size}")
    params.zip(args).foreach { (p, arg) =>
      val valid = p.kind.getType match
        case TVLParser.IDX => arg.subscript == null
        case _ => arg.name() != null
      if !valid then fail(arg.getStart, s"expected ${p.kind.getText} argument for '${p.name().getText}' in macro '$name'")
    }
  }

  def checkActor(block: BlockContext, familyIndices: Set[String]): Set[String] =
    inspect(block, familyIndices, None)

  private def inspect(block: BlockContext, initial: Set[String], definition: Option[Map[String, Token]]): Set[String] = {
    val labels = Set.newBuilder[String]
    val params = definition.getOrElse(Map.empty)

    def bind(active: Set[String], binder: NameContext): Set[String] = {
      val name = binder.getText
      if active.contains(name) || params.contains(name) then fail(binder.getStart, s"index '$name' is already bound in this scope")
      active + name
    }

    def checkParameter(name: NameContext, expected: String, slot: Index_slotContext = null): Unit =
      params.get(name.getText).foreach { kind =>
        if kind.getText != expected then
          fail(name.getStart, s"${kind.getText} parameter '${name.getText}' used in an $expected position")
        if slot != null then fail(name.getStart, s"$expected parameter '${name.getText}' must replace a whole reference")
      }

    def scan(node: ParseTree, active: Set[String], copied: Boolean): Unit = node match {
      case call: Macro_callContext =>
        if definition.isDefined then fail(call.getStart, "macro calls are forbidden in macro bodies")
        checkCall(call)
      case branch: Choose_caseContext if branch.index_range() != null =>
        scan(branch.index_range(), active, copied)
        scan(branch.block(), bind(active, branch.index_range().name()), copied = true)
      case e: Expand_stmtContext =>
        scan(e.index_range(), active, copied)
        scan(e.block(), bind(active, e.index_range().name()), copied = true)
      case branch: Receive_caseContext =>
        val headers = branch.receive_header().asScala
        // A binder in the shared block must avoid the names reserved by any of its headers
        val nested = headers.iterator.flatMap { header =>
          val msg = header.msg_name()
          val peer = header.actor_name()
          val bound = List(msg.index_slot(), peer.index_slot()).filter(MacroExpansion.ranged).foldLeft(active) { (bound, slot) =>
            if slot.binder == null then fail(slot.getStart, "a receive range requires a local index binder")
            bind(bound, slot.binder)
          }
          // Header bounds use the outer scope, scalar references can use either header binder
          scan(msg, if MacroExpansion.ranged(msg.index_slot()) then active else bound, copied)
          scan(peer, if MacroExpansion.ranged(peer.index_slot()) then active else bound, copied)
          bound
        }.toSet
        scan(branch.block(), nested, copied || headers.size > 1 || nested != active)
      case label: Label_defContext =>
        val name = label.getStart.getText
        if definition.isDefined then fail(label.getStart, "labels are forbidden in macro bodies")
        if name == "ACTOR_END" then fail(label.getStart, "ACTOR_END is reserved for actor termination")
        if copied then
          if TemplateLabels.isReserved(name) then
            fail(label.getStart, s"ambiguous reserved label '$name' in a copied block. " +
              "Use an ordinary label and specify the property explicitly.")
          labels += name
      case ref: Actor_nameContext =>
        checkParameter(ref.name(), "ACT", ref.index_slot())
        Option(ref.index_slot()).foreach(scan(_, active, copied))
      case ref: Msg_nameContext =>
        checkParameter(ref.name(), "MSG", ref.index_slot())
        Option(ref.index_slot()).foreach(scan(_, active, copied))
      case u: Index_unaryContext if u.name() != null && definition.isDefined =>
        val id = u.name().getText
        checkParameter(u.name(), "IDX")
        if !params.contains(id) && !active.contains(id) then
          fail(u.getStart, s"unbound index '$id' in macro body, pass caller indices explicitly as IDX parameters")
      case _ =>
        for i <- 0 until node.getChildCount do scan(node.getChild(i), active, copied)
    }

    scan(block, initial, copied = false)
    labels.result()
  }
}
