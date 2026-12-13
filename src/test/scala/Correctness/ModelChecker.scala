package Correctness

import org.scalatest.Assertions

import java.io.File
import java.net.URLClassLoader
import java.nio.file.{Files, Path}
import scala.jdk.CollectionConverters.*
import scala.sys.process.{Process, ProcessLogger}
import scala.util.Using

private object ModelChecker extends Assertions {
  // sbt puts project classes and dependencies in its test class loaders
  private val classpath = {
    val loaders = Iterator.iterate(getClass.getClassLoader)(_.getParent).takeWhile(_ != null)
    val entries = for {
      loader <- loaders.collect { case l: URLClassLoader => l }
      url <- loader.getURLs.iterator if url.getProtocol == "file"
    } yield Path.of(url.toURI).toString
    (entries ++ Iterator(sys.props("java.class.path"))).mkString(File.pathSeparator)
  }

  def check(backend: String, name: String, model: String, capacity: Int, holds: Boolean): Unit = {
    val required = if backend == "spin" then List("spin", "gcc") else List("pcal", "tlc")
    val path = sys.env("PATH").split(File.pathSeparator).map(Path.of(_))
    required.foreach(tool => assume(path.exists(dir => Files.isExecutable(dir.resolve(tool))), s"$tool is required"))
    val dir = Files.createTempDirectory("tvl-model-check")

    def run(command: String*)(expectedStatus: Int*): String = {
      val output = new StringBuilder
      val status = Process(command, dir.toFile).!(ProcessLogger(line => output.append(line).append('\n')))
      assert(expectedStatus.contains(status), output.toString)
      output.toString
    }

    try {
      val source = dir.resolve(s"$name.tvl")
      val target = if backend == "spin" then s"$name.pml" else s"$name.tla"
      Files.writeString(source, model)
      val javaBin = Path.of(sys.props("java.home"), "bin", "java").toString
      run(javaBin, "-cp", classpath, "main", source.toString, target, backend,
        capacity.toString, "-", "-", "weak")(0)

      if backend == "spin" then {
        val output = run("spin", "-search", "-a", "-f", "-w16", target)(0)
        val errors = if holds then 0 else 1
        assert(output.contains(s"errors: $errors"), output)
        assert(!output.contains("max search depth too small"), output)
        if !holds then assert(output.contains("acceptance cycle") || output.contains("assertion violated"), output)
      } else {
        run("pcal", "-nocfg", target)(0)
        val expectedStatus = if holds then List(0) else List(12, 13)
        val output = run("tlc", "-workers", "1", target)(expectedStatus*)
        if holds then assert(output.contains("No error has been found"), output)
        else {
          val temporalViolation = output.contains("Temporal properties were violated") ||
            output.linesIterator.exists(_.matches("""Error: Temporal property .+ was violated\."""))
          val invariantViolation = output.contains("Invariant") && output.contains("is violated")
          assert(temporalViolation || invariantViolation, output)
        }
      }
    } finally {
      Using.resource(Files.walk(dir))(_.iterator.asScala.toList.reverse.foreach(Files.delete))
    }
  }
}
