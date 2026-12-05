



output "lex_bot_alias_arn" {
  value = aws_cloudformation_stack.lex_connect_integration.outputs["LexBotAliasArn"]
}
output "lex_connect_association_id" {
  value = aws_cloudformation_stack.lex_connect_integration.outputs["ConnectAssociationId"]
}
output "connect_monitor_instance_id" {
  value = data.aws_connect_instance.existing.id
}
output "ctr_archive_bucket_name" {
  value = aws_s3_bucket.ctr_archive.bucket
}
output "ctr_kinesis_stream_name" {
  value = aws_kinesis_stream.ctr_stream.name
}

output "connect_alarm_names" {
  value = concat(
    [for a in aws_cloudwatch_metric_alarm.contact_flow_errors : a.alarm_name],
    [for a in aws_cloudwatch_metric_alarm.contact_flow_fatal_errors : a.alarm_name],
    [aws_cloudwatch_metric_alarm.missed_calls.alarm_name]
  )
}

output "bank_agent_user_ids" {
  value = module.amazon_connect.user_ids
}

output "bank_routing_profile_ids" {
  value = module.amazon_connect.routing_profile_ids
}

output "bank_security_profile_id" {
  value = module.amazon_connect.security_profile_id
}

output "bank_quick_connect_ids" {
  value = module.amazon_connect.quick_connect_ids
}

output "bank_queue_settings" {
  value = {
    cards = {
      managed      = "existing (read-only)"
      max_contacts = data.aws_connect_queue.cards_queues.max_contacts
      hours_id     = data.aws_connect_queue.cards_queues.hours_of_operation_id
    }
    fraud = {
      managed      = "existing (read-only)"
      max_contacts = data.aws_connect_queue.fraud_queues.max_contacts
      hours_id     = data.aws_connect_queue.fraud_queues.hours_of_operation_id
    }
    general = {
      managed      = "terraform"
      max_contacts = aws_connect_queue.general.max_contacts
      hours_id     = aws_connect_queue.general.hours_of_operation_id
    }
  }
}
