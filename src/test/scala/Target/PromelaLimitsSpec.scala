package Target

import Translator.Frontend.FrontendPipeline
import Translator.Target.Promela
import org.antlr.v4.runtime.CharStreams
import org.scalatest.funsuite.AnyFunSuite

import java.io.File
import java.nio.file.{Files, Path}
import scala.jdk.CollectionConverters.*
import scala.sys.process.{Process, ProcessLogger}
import scala.util.Using

class PromelaLimitsSpec extends AnyFunSuite {
  private def translate(count: Int) = {
    val source =
      s"""module Messages
         |actor A { receive alts { M[j in 1..$count] from B => { skip } } }
         |actor B { send 2 M[1] to A; send M[1] to C }
         |actor C { receive M[1] from B }""".stripMargin
    val result = FrontendPipeline.run(CharStreams.fromString(source), debug = false)
    new Promela().translate(result.ir)
  }

  test("a single mtype accepts 255 distinct messages even with duplicates across channels") {
    val code = translate(255)
    val types = code.linesIterator.find(_.startsWith("mtype =")).get
    assert(types.split(",").length == 255)
    assume(sys.env("PATH").split(File.pathSeparator).exists(d => Files.isExecutable(Path.of(d, "spin"))))
    val dir = Files.createTempDirectory("tvl-mtype")
    try {
      Files.writeString(dir.resolve("Short.pml"), code)
      val output = new StringBuilder
      val status = Process(Seq("spin", "-a", "Short.pml"), dir.toFile).!(ProcessLogger(s => output.append(s).append('\n')))
      assert(status == 0 && Files.exists(dir.resolve("pan.c")), output.toString)
    } finally {
      Using.resource(Files.walk(dir))(_.iterator.asScala.toList.reverse.foreach(Files.delete))
    }
  }

  test("Promela rejects 256 distinct messages at code generation") {
    val error = intercept[IllegalArgumentException](translate(256))
    for (part <- List("Promela", "mtype", "256", "255")) assert(error.getMessage.contains(part), error.getMessage)
  }
}
