variable "user_name" {
  type    = string
  default = "ar_demo"
}

variable "user_password" {
  type      = string
  sensitive = true
}

variable "first_name" {
  type    = string
  default = "bank"
}

variable "last_name" {
  type    = string
  default = "agent123"
}

variable "routing_profile_name" {
  type    = string
  default = "ar_bank_routing_demo_profile"
}

variable "security_profile_name" {
  type    = string
  default = "ar_demo_sec"
}

variable "contact_flow_id" {
  type    = string
  default = "a2f384c0-a238-4df0-940e-bb746ac909a4"
}

variable "quick_connect_name" {
  type    = string
  default = "ar_demo_connect_bank"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["default", "dev", "qa"], var.environment)
    error_message = "Environment must be default, dev or qa."
  }
}
