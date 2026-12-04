# Existing shared Amazon Connect instance (read-only; never managed by this repo)
data "aws_connect_instance" "existing" {
  instance_alias = "digiclarity-training-v1"
}

# Existing bank queues (read-only)
data "aws_connect_queue" "cards_queues" {
  instance_id = data.aws_connect_instance.existing.id
  name        = "ar_Cards_Queue"
}

data "aws_connect_queue" "fraud_queues" {
  instance_id = data.aws_connect_instance.existing.id
  name        = "ar_Fraud_Queue"
}
