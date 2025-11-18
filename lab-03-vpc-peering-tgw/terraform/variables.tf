variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "environment_name" {
  description = "Environment name prefix"
  type        = string
  default     = "Lab03"
}

variable "deployment_type" {
  description = "Deployment type: VPCPeering, TransitGateway, or Both"
  type        = string
  default     = "Both"
  validation {
    condition     = contains(["VPCPeering", "TransitGateway", "Both"], var.deployment_type)
    error_message = "Deployment type must be VPCPeering, TransitGateway, or Both."
  }
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "vpc_a_cidr" {
  description = "CIDR block for VPC A"
  type        = string
  default     = "10.1.0.0/16"
}

variable "vpc_b_cidr" {
  description = "CIDR block for VPC B"
  type        = string
  default     = "10.2.0.0/16"
}

variable "vpc_c_cidr" {
  description = "CIDR block for VPC C"
  type        = string
  default     = "10.3.0.0/16"
}
