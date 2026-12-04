resource "aws_connect_contact_flow" "demo_with_tf" {
  instance_id = data.aws_connect_instance.existing.id
  name        = "ar_demo_tf"
  description = "for demo only with terraform"
  type        = "CONTACT_FLOW"
  content = templatefile(
    "${path.module}/ar_practice.json.tftpl",
    {
      cards_queue_arn = data.aws_connect_queue.cards_queues.arn
      fraud_queue_arn = data.aws_connect_queue.fraud_queues.arn
    }
  )
  tags = {
    "Name"        = "Test contact flow"
    "Application" = "Terraform"
    "Method"      = "Create"
    "user"        = "aryan_rangani"
  }
}
# Customer verification flow using Lambda
resource "aws_connect_contact_flow" "customer_verification" {
  instance_id = data.aws_connect_instance.existing.id
  name        = "ar_customer_verification_tf"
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
