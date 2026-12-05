variable "instance_id" {
  type = string
}

variable "name_prefix" {
  type = string
}

variable "user_password" {
  type      = string
  sensitive = true
}

variable "cards_queue_id" {
  type = string
}

variable "fraud_queue_id" {
  type = string
}

variable "cards_transfer_flow_id" {
  type = string
}

variable "fraud_transfer_flow_id" {
  type = string
}
