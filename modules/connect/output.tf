output "security_profile_id" {
  value = aws_connect_security_profile.bank_agent.security_profile_id
}

output "routing_profile_ids" {
  value = { for k, v in aws_connect_routing_profile.path : k => v.routing_profile_id }
}

output "user_ids" {
  value = { for k, v in aws_connect_user.agent : k => v.user_id }
}

output "quick_connect_ids" {
  value = { for k, v in aws_connect_quick_connect.path : k => v.quick_connect_id }
}

output "existing_cards_routing_profile_id" {
  value = data.aws_connect_routing_profile.cards_routing.routing_profile_id
}
