variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project name prefix for resources"
  type        = string
  default     = "Lab21"
}

variable "email_address" {
  description = "Email address for budget and billing alerts"
  type        = string
  validation {
    condition     = can(regex("^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}$", var.email_address))
    error_message = "Must be a valid email address."
  }
}

variable "monthly_budget_limit" {
  description = "Monthly budget limit in USD"
  type        = number
  default     = 100
  validation {
    condition     = var.monthly_budget_limit >= 10 && var.monthly_budget_limit <= 10000
    error_message = "Monthly budget must be between 10 and 10000 USD."
  }
}

variable "ec2_budget_limit" {
  description = "EC2 service budget limit in USD"
  type        = number
  default     = 50
  validation {
    condition     = var.ec2_budget_limit >= 5 && var.ec2_budget_limit <= 5000
    error_message = "EC2 budget must be between 5 and 5000 USD."
  }
}

variable "project_budget_limit" {
  description = "Project-specific budget limit in USD"
  type        = number
  default     = 20
  validation {
    condition     = var.project_budget_limit >= 5 && var.project_budget_limit <= 1000
    error_message = "Project budget must be between 5 and 1000 USD."
  }
}

variable "warning_threshold" {
  description = "CloudWatch billing alarm warning threshold in USD"
  type        = number
  default     = 50
  validation {
    condition     = var.warning_threshold >= 1
    error_message = "Warning threshold must be at least 1 USD."
  }
}

variable "critical_threshold" {
  description = "CloudWatch billing alarm critical threshold in USD"
  type        = number
  default     = 100
  validation {
    condition     = var.critical_threshold >= 1
    error_message = "Critical threshold must be at least 1 USD."
  }
}

variable "emergency_threshold" {
  description = "CloudWatch billing alarm emergency threshold in USD"
  type        = number
  default     = 150
  validation {
    condition     = var.emergency_threshold >= 1
    error_message = "Emergency threshold must be at least 1 USD."
  }
}

variable "tags" {
  description = "Additional tags to apply to all resources"
  type        = map(string)
  default = {
    Lab         = "Lab21"
    Environment = "Monitoring"
    ManagedBy   = "Terraform"
  }
}
