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
  default = "416ae9d3-f6dd-4e00-bd62-8c4c3a49e79c"
}

variable "quick_connect_name" {
  type    = string
  default = "ar_demo_connect_bank"
}

variable "database_password" {
  type      = string
  sensitive = true
}

variable "api_secret" {
  type      = string
  sensitive = true
}

variable "environment" {
  description = "Deployment environment"
  type        = string

  validation {
    condition     = contains(["default", "dev", "qa"], var.environment)
    error_message = "Environment must be dev or qa."
  }
}
