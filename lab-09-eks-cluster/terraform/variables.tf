variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "environment_name" {
  description = "Environment name"
  type        = string
  default     = "Lab09"
}

variable "cluster_name" {
  description = "EKS cluster name"
  type        = string
  default     = "lab09-eks-cluster"
}

variable "vpc_cidr" {
  description = "VPC CIDR"
  type        = string
  default     = "10.0.0.0/16"
}

variable "node_instance_type" {
  description = "Node instance type"
  type        = string
  default     = "t3.medium"
}

variable "node_group_min" {
  description = "Minimum nodes"
  type        = number
  default     = 2
}

variable "node_group_max" {
  description = "Maximum nodes"
  type        = number
  default     = 6
}

variable "node_group_desired" {
  description = "Desired nodes"
  type        = number
  default     = 2
}
