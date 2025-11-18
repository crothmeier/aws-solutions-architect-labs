variable "source_region" {
  description = "Source AWS region"
  type        = string
  default     = "us-east-1"
}

variable "destination_region" {
  description = "Destination AWS region for replication"
  type        = string
  default     = "us-west-2"
}

variable "environment_name" {
  description = "Environment name prefix for resources"
  type        = string
  default     = "Lab12"
}
