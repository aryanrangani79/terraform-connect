# Existing bank flows and hours (read-only; managed outside this repo)


data "aws_connect_hours_of_operation" "bank_business_hours" {
  instance_id = data.aws_connect_instance.existing.id
  name        = "ar_Bank_Business_Hours"
}

data "aws_connect_contact_flow" "cards_transfer" {
  instance_id = data.aws_connect_instance.existing.id
  name        = "ar_Bank_Queue_Transfer_Cards_Flow"
}

data "aws_connect_contact_flow" "fraud_transfer" {
  instance_id = data.aws_connect_instance.existing.id
  name        = "ar_Bank_Queue_Transfer_Fraud_Flow"
}
