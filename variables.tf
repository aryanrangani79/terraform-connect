variable "name_prefix" {
  description = "Prefix for Terraform-created Connect resources"
  type        = string
  default     = "ar_bank"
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

variable "user_password" {
  description = "Initial password for the Connect agents. Supply through TF_VAR_user_password, never in a file."
  type        = string
  sensitive   = true
  nullable    = false

  validation {
    condition = (
      length(var.user_password) >= 8 &&
      length(var.user_password) <= 64 &&
      can(regex("[A-Z]", var.user_password)) &&
      can(regex("[a-z]", var.user_password)) &&
      can(regex("[0-9]", var.user_password))
    )
    error_message = "user_password must be 8-64 characters with at least one uppercase letter, one lowercase letter and one digit."
  }
}

variable "enable_ctr_streaming" {
  description = "Connect contact trace records to this project's Kinesis stream. Changes a setting on the shared instance, so keep false unless approved."
  type        = bool
  default     = false
}

variable "alarm_email" {
  description = "Optional email for alarm notifications. Supply with TF_VAR_alarm_email; do not commit it."
  type        = string
  default     = ""
}
