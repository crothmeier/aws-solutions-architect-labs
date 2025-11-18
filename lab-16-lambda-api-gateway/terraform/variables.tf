variable "environment_name" {
  description = "Environment name prefix for resources"
  type        = string
  default     = "Lab16"
}

variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-east-1"
}

variable "lambda_runtime_python" {
  description = "Lambda runtime for Python functions"
  type        = string
  default     = "python3.11"
}

variable "lambda_runtime_nodejs" {
  description = "Lambda runtime for Node.js functions"
  type        = string
  default     = "nodejs18.x"
}

variable "lambda_timeout" {
  description = "Lambda function timeout in seconds"
  type        = number
  default     = 30
}

variable "lambda_memory_size" {
  description = "Lambda function memory size in MB"
  type        = number
  default     = 256
}

variable "api_throttle_burst_limit" {
  description = "API Gateway throttle burst limit"
  type        = number
  default     = 5000
}

variable "api_throttle_rate_limit" {
  description = "API Gateway throttle rate limit (requests per second)"
  type        = number
  default     = 10000
}

variable "api_stage_name" {
  description = "API Gateway stage name"
  type        = string
  default     = "prod"
}

variable "tags" {
  description = "Common tags for all resources"
  type        = map(string)
  default = {
    Lab         = "Lab16"
    ManagedBy   = "Terraform"
    Environment = "Development"
  }
}
