locals {
  monitored_flows = toset(["${var.name_prefix}_main_ivr_tf", "${var.name_prefix}_customer_verification_tf"])
}

resource "aws_cloudwatch_metric_alarm" "contact_flow_errors" {
  for_each = local.monitored_flows

  alarm_name          = "ar_connect_flow_errors_${each.key}"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  metric_name         = "ContactFlowErrors"
  namespace           = "AWS/Connect"
  period              = 300
  statistic           = "Sum"
  threshold           = 1
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alarms.arn]

  dimensions = {
    InstanceId      = data.aws_connect_instance.existing.id
    MetricGroup     = "ContactFlow"
    ContactFlowName = each.key
  }
}

resource "aws_cloudwatch_metric_alarm" "contact_flow_fatal_errors" {
  for_each = local.monitored_flows

  alarm_name          = "ar_connect_flow_fatal_errors_${each.key}"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  metric_name         = "ContactFlowFatalErrors"
  namespace           = "AWS/Connect"
  period              = 300
  statistic           = "Sum"
  threshold           = 1
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alarms.arn]

  dimensions = {
    InstanceId      = data.aws_connect_instance.existing.id
    MetricGroup     = "ContactFlow"
    ContactFlowName = each.key
  }
}

resource "aws_cloudwatch_metric_alarm" "missed_calls" {
  alarm_name          = "${var.name_prefix}_connect_missed_calls"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  metric_name         = "MissedCalls"
  namespace           = "AWS/Connect"
  period              = 300
  statistic           = "Sum"
  threshold           = 1
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alarms.arn]

  dimensions = {
    InstanceId  = data.aws_connect_instance.existing.id
    MetricGroup = "VoiceCalls"
  }
}
