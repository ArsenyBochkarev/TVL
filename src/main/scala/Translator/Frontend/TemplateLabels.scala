package Translator.Frontend

import java.util.Locale

/** Template names are matched against the original spelling of a label */
private[Frontend] object TemplateLabels {
  private val ExpiredPrefix = "expired_msg_"
  private val DetectedSuffix = "_loss_detected"

  def isFailure(name: String): Boolean = name.toLowerCase(Locale.ROOT).startsWith("fail_")
  def isStart(name: String): Boolean = name.toLowerCase(Locale.ROOT).startsWith("start_")
  def isExpired(name: String): Boolean = name.startsWith(ExpiredPrefix)

  def isReserved(name: String): Boolean =
    isFailure(name) || isStart(name) || isExpired(name) || name.endsWith(DetectedSuffix)

  def detectionLabel(expired: String): String = expired.stripPrefix(ExpiredPrefix) + DetectedSuffix
}
