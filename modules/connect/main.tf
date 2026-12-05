locals {
  # One entry per support path. Add a path here to add a full set of resources.
  paths = {
    cards = {
      queue_id = var.cards_queue_id
      flow_id  = var.cards_transfer_flow_id
    }
    fraud = {
      queue_id = var.fraud_queue_id
      flow_id  = var.fraud_transfer_flow_id
    }
  }
}

# Existing bank routing profile (read-only; used by the console agent bankagent1)
data "aws_connect_routing_profile" "cards_routing" {
  instance_id = var.instance_id
  name        = "ar_Card_Routing"
}

# Security profile shared by the bank agents
resource "aws_connect_security_profile" "bank_agent" {
  instance_id = var.instance_id

  name        = "${var.name_prefix}_agent_sec_tf"
  description = "Bank helpline agent permissions"

  permissions = [
    "BasicAgentAccess",
    "OutboundCallAccess",
    "CallRecordings"
  ]
}

# One routing profile per support path
resource "aws_connect_routing_profile" "path" {
  for_each = local.paths

  instance_id = var.instance_id

  name                      = "${var.name_prefix}_${each.key}_routing_tf"
  description               = "Bank ${each.key} support routing"
  default_outbound_queue_id = each.value.queue_id

  media_concurrencies {
    channel     = "VOICE"
    concurrency = 1

    cross_channel_behavior {
      behavior_type = "ROUTE_ANY_CHANNEL"
    }
  }

  queue_configs {
    channel  = "VOICE"
    delay    = 0
    priority = 1
    queue_id = each.value.queue_id
  }
}

# One agent per support path
resource "aws_connect_user" "agent" {
  for_each = local.paths

  instance_id = var.instance_id

  name     = "${var.name_prefix}_${each.key}_agent_tf"
  password = var.user_password

  routing_profile_id   = aws_connect_routing_profile.path[each.key].routing_profile_id
  security_profile_ids = [aws_connect_security_profile.bank_agent.security_profile_id]

  identity_info {
    first_name = "Bank"
    last_name  = "${title(each.key)}Agent"
  }

  phone_config {
    after_contact_work_time_limit = 0
    phone_type                    = "SOFT_PHONE"
  }

  lifecycle {
    ignore_changes = [password]
  }
}

# One quick connect per path (queue plus that path's transfer flow)
resource "aws_connect_quick_connect" "path" {
  for_each = local.paths

  instance_id = var.instance_id

  name        = "${var.name_prefix}_to_${each.key}_tf"
  description = "Transfer to bank ${each.key} support"

  quick_connect_config {
    quick_connect_type = "QUEUE"

    queue_config {
      queue_id        = each.value.queue_id
      contact_flow_id = each.value.flow_id
    }
  }
}
