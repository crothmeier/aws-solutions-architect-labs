variable "environment_name" {
  description = "Environment name prefix"
  type        = string
  default     = "Lab17"
}

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "lambda_runtime" {
  description = "Lambda runtime version"
  type        = string
  default     = "python3.11"
}

variable "reserved_concurrent_executions" {
  description = "Reserved concurrent executions"
  type        = number
  default     = 100
}

variable "tags" {
  description = "Common tags"
  type        = map(string)
  default = {
    Lab       = "Lab17"
    ManagedBy = "Terraform"
  }
}
