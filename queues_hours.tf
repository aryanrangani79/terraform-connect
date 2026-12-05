# Day 7: hours of operation managed by Terraform
resource "aws_connect_hours_of_operation" "extended" {
  instance_id = data.aws_connect_instance.existing.id
  name        = "${var.name_prefix}_extended_hours_tf"
  description = "Mon-Sat 08:00-20:00 for general enquiries"
  time_zone   = "Asia/Kolkata"

  dynamic "config" {
    for_each = ["MONDAY", "TUESDAY", "WEDNESDAY", "THURSDAY", "FRIDAY", "SATURDAY"]

    content {
      day = config.value

      start_time {
        hours   = 8
        minutes = 0
      }

      end_time {
        hours   = 20
        minutes = 0
      }
    }
  }
}

# Day 5: a queue with its own capacity and caller ID settings
resource "aws_connect_queue" "general" {
  instance_id           = data.aws_connect_instance.existing.id
  name                  = "${var.name_prefix}_general_tf"
  description           = "General bank enquiries"
  hours_of_operation_id = aws_connect_hours_of_operation.extended.hours_of_operation_id
  max_contacts          = 10

  outbound_caller_config {
    outbound_caller_id_name = "Bank Helpline"
  }
}
