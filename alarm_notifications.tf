resource "aws_sns_topic" "alarms" {
  name              = "${var.name_prefix}_connect_alarms"
  kms_master_key_id = aws_kms_key.bank_connect_key.arn
}

# Optional: created only when an address is supplied at run time.
resource "aws_sns_topic_subscription" "alarm_email" {
  count = var.alarm_email == "" ? 0 : 1

  topic_arn = aws_sns_topic.alarms.arn
  protocol  = "email"
  endpoint  = var.alarm_email
}
