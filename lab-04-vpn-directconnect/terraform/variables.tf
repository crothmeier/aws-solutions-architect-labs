variable "aws_region" {
  default = "us-east-1"
}

variable "environment_name" {
  default = "Lab04"
}

variable "instance_type" {
  default = "t3.micro"
}

variable "aws_vpc_cidr" {
  default = "10.0.0.0/16"
}

variable "onprem_vpc_cidr" {
  default = "192.168.0.0/16"
}
