variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "environment_name" {
  description = "Environment name"
  type        = string
  default     = "Lab10"
}

variable "vpc_cidr" {
  description = "VPC CIDR"
  type        = string
  default     = "10.0.0.0/16"
}

variable "base_on_demand_capacity" {
  description = "Minimum On-Demand instances"
  type        = number
  default     = 2
}

variable "on_demand_percentage_above_base" {
  description = "Percentage On-Demand above base"
  type        = number
  default     = 0
}

variable "min_size" {
  description = "Minimum instances"
  type        = number
  default     = 2
}

variable "max_size" {
  description = "Maximum instances"
  type        = number
  default     = 10
}

variable "desired_capacity" {
  description = "Desired instances"
  type        = number
  default     = 4
}
