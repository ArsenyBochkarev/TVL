package Correctness

import Translator.Frontend.FrontendPipeline
import Translator.Target.{Curtis, PlusCal, Promela, TargetTranslator}
import org.antlr.v4.runtime.CharStreams
import org.scalatest.funsuite.AnyFunSuite

import java.nio.file.{Files, Path}
import scala.jdk.CollectionConverters.*
import scala.sys.process.{Process, ProcessLogger}
import scala.util.Using

class ParallelSemanticsSpec extends AnyFunSuite {
  private val source =
    """module Handshake
      |actor A {
      |  send First to B
      |  parallel { receive Ack from B } and { send Second to B } and { send Req to Gate }
      |}
      |actor Gate { receive Req from A; send Open to B }
      |actor B { receive Open from Gate; receive First from A; send Ack to A; receive Second from A }
      |actor C {
      |  parallel { receive Missing from A } and { receive Missing from B }
      |  escaped: skip
      |}
      |specs { ltl Progress: "(F (A.ACTOR_END && B.ACTOR_END)) && (G !C.escaped)"; }
      |""".stripMargin

  for ((backend, tools) <- List("spin" -> List("spin", "gcc"), "tla" -> List("pcal", "tlc"), "curtis" -> List("curtis"))) {
    test(s"$backend allows enabled siblings to finish and waits when every branch is blocked") {
      val path = sys.env("PATH").split(java.io.File.pathSeparator).map(Path.of(_))
      tools.foreach(tool => assume(path.exists(dir => Files.isExecutable(dir.resolve(tool))), s"$tool is required"))
      val dir = Files.createTempDirectory("tvl-parallel-check")
      def run(command: String*): String = {
        val output = new StringBuilder
        val log = ProcessLogger(line => output.append(line).append('\n'))
        assert(Process(command, dir.toFile).!(log) == 0, output.toString)
        output.toString
      }
      try {
        val model = FrontendPipeline.run(CharStreams.fromString(source), debug = false)
        val (target, ext): (TargetTranslator, String) = backend match {
          case "spin" => (new Promela, "pml")
          case "tla" => (new PlusCal, "tla")
          case "curtis" => (new Curtis, "tvir")
        }
        val file = s"Handshake.$ext"
        target.setOutputFile(dir.resolve(file).toString)
        target.setChannelSizeLimit(1)
        target.setEnabledProperties(model.templateSpecs)
        target.setUserLabels(model.labels)
        Files.writeString(dir.resolve(file), Seq(target.translate(model.ir), target.generateTemplateSpecs,
          target.generateUserSpecs(model.userSpecs, backend)).mkString("\n"))
        backend match {
          case "spin" =>
            val result = run("spin", "-search", "-a", "-w16", file)
            assert(result.contains("errors: 0"), result)
          case "tla" =>
            run("pcal", "-nocfg", file)
            val result = run("tlc", "-workers", "1", file)
            assert(result.contains("No error has been found"), result)
          case "curtis" =>
            val result = run("curtis", "--channel-size", "1", file)
            assert(result.contains("Progress: HOLDS"), result)
        }
      } finally {
        Using.resource(Files.walk(dir))(_.iterator.asScala.toList.reverse.foreach(Files.delete))
      }
    }
  }
}
