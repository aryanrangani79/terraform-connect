variable "name_prefix" {
  description = "Prefix for Terraform-created Connect resources"
  type        = string
  default     = "ar_bank"
}

variable "user_password" {
  description = "Initial password for the Connect agents (plan-only placeholder until Day 14 work)"
  type        = string
  sensitive   = true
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

locals {
  # S3 bucket names and CloudFormation stack names do not allow underscores
  name_prefix_dashed = replace(var.name_prefix, "_", "-")
}
