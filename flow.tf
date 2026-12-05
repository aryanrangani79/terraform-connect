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
      customer_queue_flow_arn = data.aws_connect_contact_flow.bank_customer_queue.arn
      agent_whisper_flow_arn  = data.aws_connect_contact_flow.bank_agent_whisper.arn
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
