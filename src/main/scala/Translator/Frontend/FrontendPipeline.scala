package Translator.Frontend

import org.antlr.v4.runtime.*
import Grammar.*

class FrontendException(message: String) extends RuntimeException(message)

private[Frontend] object FrontendException {
  // Carry the call site through reparsing for errors detected after expansion
  final class InlinedToken(source: Token, val context: String) extends CommonToken(source)

  def position(token: Token): String = s"line ${token.getLine}:${token.getCharPositionInLine + 1}"

  def fail(token: Token, message: String): Nothing = {
    val context = token match
      case t: InlinedToken => t.context
      case _ => ""
    throw new FrontendException(s"${position(token)}: $message$context")
  }
}

object FrontendPipeline {
  private val errors = new BaseErrorListener {
    override def syntaxError(recognizer: Recognizer[?, ?], offendingSymbol: Any,
                             line: Int, column: Int, message: String, e: RecognitionException): Unit = {
      (recognizer, offendingSymbol) match
        case (p: TVLParser, end: Token) if end.getText == "}" && Option(p.getTokenStream.LT(-1)).exists(_.getText == ":") =>
          p.getInvokingContext(TVLParser.RULE_actor_def) match
            case actor: TVLParser.Actor_defContext =>
              val label = p.getTokenStream.LT(-2)
              def spelling(name: String): String =
                if p.getTokenStream.getTokenSource.isInstanceOf[ListTokenSource] then Mangling.display(name) else name
              throw new FrontendException(
                s"line ${label.getLine}:${label.getCharPositionInLine + 1}: label '${spelling(label.getText)}' " +
                s"must be followed by a statement in the same block (in actor ${spelling(actor.actor_name().getText)})")
            case _ => ()
        case _ => ()
      throw new FrontendException(s"line $line:${column + 1}: $message")
    }
  }

  private def checkSyntax(recognizer: Recognizer[?, ?]): Unit = {
    recognizer.removeErrorListeners()
    recognizer.addErrorListener(errors)
  }

  private def tokenize(input: CharStream): CommonTokenStream = {
    val lexer = new TVLLexer(input)
    checkSyntax(lexer)
    new CommonTokenStream(lexer)
  }

  private def checkedParser(tokens: CommonTokenStream): TVLParser = {
    val parser = new TVLParser(tokens)
    checkSyntax(parser)
    parser
  }

  def parse(tokens: CommonTokenStream): TVLParser.ProgramContext =
    checkedParser(tokens).program()

  /** Evaluates a constant actor or label index from the text of a verification formula
    * For `instance Tail of A[3]`, this evaluates `1+2` in `A[1+2].ready` to 3
    * so label resolution can identify the same actor as in `Tail.ready`
    */
  def evaluateFormulaIndexes(source: String): BigInt = {
    val p = checkedParser(tokenize(CharStreams.fromString(source)))
    val expression = p.index_expr()
    if p.getCurrentToken.getType != Token.EOF then
      throw new FrontendException(s"unexpected '${p.getCurrentToken.getText}' in index [$source]")
    MacroExpansion.evaluate(expression)
  }

  def run(input: CharStream, debug: Boolean): FrontendResult = {
    val tokens = tokenize(input)
    val tree = MacroExpansion.expand(parse(tokens), tokens)
    val visitor = new ASTVisitor(debug)
    visitor.visitProgram(tree)

    FrontendResult(
      ir = visitor.getIR,
      templateSpecs = visitor.getTemplateSpecs,
      userSpecs = visitor.getUserSpecs,
      labels = visitor.getLabels
    )
  }
}
