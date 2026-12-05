resource "aws_connect_contact_flow" "bank_main_ivr" {
  instance_id = data.aws_connect_instance.existing.id
  name        = "${var.name_prefix}_main_ivr_tf"
  description = "Bank Card Helpline main IVR (Terraform-managed copy of ar_practice)"
  type        = "CONTACT_FLOW"
  content = templatefile(
    "${path.module}/ar_practice.json.tftpl",
    {
      cards_queue_arn         = data.aws_connect_queue.cards_queues.arn
      fraud_queue_arn         = data.aws_connect_queue.fraud_queues.arn
      customer_queue_flow_arn = aws_connect_contact_flow.customer_queue.arn
      agent_whisper_flow_arn  = aws_connect_contact_flow.agent_whisper.arn
      business_hours_arn      = data.aws_connect_hours_of_operation.bank_business_hours.arn
    }
  )
  tags = {
    "Name"        = "Bank Main IVR"
    "Application" = "Terraform"
    "Method"      = "Create"
    "user"        = "aryan_rangani"
  }
}
# Customer verification flow using Lambda
resource "aws_connect_contact_flow" "customer_verification" {
  instance_id = data.aws_connect_instance.existing.id
  name        = "${var.name_prefix}_customer_verification_tf"
  description = "Customer ID verification through Lambda"
  type        = "CONTACT_FLOW"

  content = templatefile("${path.module}/ar_customer_verification.json.tftpl", {
    customer_lambda_arn = aws_lambda_function.customer_lookup.arn
  })

  tags = {
    Name        = "Customer Verification Flow"
    Application = "Terraform"
    Method      = "Lambda"
    user        = "aryan_rangani"
  }

  depends_on = [
    aws_connect_lambda_function_association.customer_lookup_association
  ]
}

# Day 2: customer queue flow and agent whisper flow, managed as code
resource "aws_connect_contact_flow" "customer_queue" {
  instance_id = data.aws_connect_instance.existing.id
  name        = "${var.name_prefix}_customer_queue_tf"
  description = "Message played to customers waiting in queue"
  type        = "CUSTOMER_QUEUE"
  content     = templatefile("${path.module}/flows/customer_queue.json.tftpl", {})
}

resource "aws_connect_contact_flow" "agent_whisper" {
  instance_id = data.aws_connect_instance.existing.id
  name        = "${var.name_prefix}_agent_whisper_tf"
  description = "Message played to the agent before the call connects"
  type        = "AGENT_WHISPER"
  content     = templatefile("${path.module}/flows/agent_whisper.json.tftpl", {})
}
