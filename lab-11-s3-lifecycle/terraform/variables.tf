variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-east-1"
}

variable "environment_name" {
  description = "Environment name prefix for resources"
  type        = string
  default     = "Lab11"
}

variable "enable_mfa_delete" {
  description = "Enable MFA Delete on buckets (requires root account with MFA)"
  type        = bool
  default     = false
}
