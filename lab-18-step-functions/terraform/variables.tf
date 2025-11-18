variable "environment_name" {
  default = "Lab18"
}

variable "aws_region" {
  default = "us-east-1"
}

variable "tags" {
  default = {
    Lab = "Lab18"
    ManagedBy = "Terraform"
  }
}
