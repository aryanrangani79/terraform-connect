module "amazon_connect" {
  source = "./modules/connect"

  instance_id   = data.aws_connect_instance.existing.id
  name_prefix   = var.name_prefix
  user_password = var.user_password

  cards_queue_id = data.aws_connect_queue.cards_queues.queue_id
  fraud_queue_id = data.aws_connect_queue.fraud_queues.queue_id

  cards_transfer_flow_id = data.aws_connect_contact_flow.cards_transfer.contact_flow_id
  fraud_transfer_flow_id = data.aws_connect_contact_flow.fraud_transfer.contact_flow_id
}
