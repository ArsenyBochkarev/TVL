package Translator.Frontend

import java.nio.charset.StandardCharsets.US_ASCII
import java.util.HexFormat

/** Encodes some of TVL names:
  * - actor family members (`A[2]`),
  * - indexed messages (`Ping[2]`) and
  * - labels copied by grouped or ranged receive alternatives (`seen[1][3]`)
  *
  * Plain actor, message, label and user-defined property names keep their spelling unless they
  * contain `TVLx`. Such names are escaped to avoid collisions with generated identifiers
  *
  * Promela and PlusCal also encode a queue's endpoint pair if either internal actor name
  * contains `_` or `TVLx`. Other queues use `Q_receiver_sender`
  *
  * verifier.py decodes these identifiers when rendering diagnostics
  */
object Mangling:
  private val prefix = "TVLx"
  private val hex = HexFormat.of()
  private val encoded = (prefix + "[amlsq]((?:[0-9a-f]{2})+)z").r

  private def encode(kind: Char, spelling: String): String =
    s"$prefix$kind${hex.formatHex(spelling.getBytes(US_ASCII))}z"

  def literal(name: String): String =
    if name.contains(prefix) then encode('s', name) else name

  def actor(base: String, index: BigInt): String = encode('a', s"$base[$index]")

  def message(base: String, index: BigInt): String = encode('m', s"$base[$index]")

  def label(base: String, indices: List[BigInt]): String =
    if indices.isEmpty then literal(base)
    else encode('l', base + indices.map(i => s"[$i]").mkString)

  def display(name: String): String = name match
    case encoded(payload) =>
      val spelling = new String(hex.parseHex(payload), US_ASCII)
      if spelling.matches("[a-zA-Z0-9_\\[\\]\\-]+") then spelling else name
    case _ => name

  def displayText(text: String): String = encoded.replaceAllIn(text, m => display(m.matched))

  val queueEndpoints = """Q\[([a-zA-Z_0-9]+)\]\[([a-zA-Z_0-9]+)\]""".r

  /** Q_A_B is unambiguous for two plain, underscore-free endpoints */
  def channel(receiver: String, sender: String): String =
    if List(receiver, sender).exists(s => s.contains('_') || s.contains(prefix)) then
      encode('q', s"Q[${display(receiver)}][${display(sender)}]")
    else s"Q_${receiver}_$sender"
