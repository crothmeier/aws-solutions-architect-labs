terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

data "aws_ami" "amazon_linux_2023" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }
}

# AWS VPC
resource "aws_vpc" "aws_vpc" {
  cidr_block           = var.aws_vpc_cidr
  enable_dns_hostnames = true
  tags = {
    Name = "${var.environment_name}-AWS-VPC"
  }
}

resource "aws_subnet" "aws_subnet" {
  vpc_id                  = aws_vpc.aws_vpc.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true
  tags = {
    Name = "${var.environment_name}-AWS-Subnet"
  }
}

resource "aws_internet_gateway" "aws_igw" {
  vpc_id = aws_vpc.aws_vpc.id
}

resource "aws_route_table" "aws_rt" {
  vpc_id = aws_vpc.aws_vpc.id
}

resource "aws_route" "aws_route" {
  route_table_id         = aws_route_table.aws_rt.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.aws_igw.id
}

resource "aws_route_table_association" "aws_rta" {
  subnet_id      = aws_subnet.aws_subnet.id
  route_table_id = aws_route_table.aws_rt.id
}

# On-Prem VPC
resource "aws_vpc" "onprem_vpc" {
  cidr_block           = var.onprem_vpc_cidr
  enable_dns_hostnames = true
  tags = {
    Name = "${var.environment_name}-OnPrem-VPC"
  }
}

resource "aws_subnet" "onprem_subnet" {
  vpc_id                  = aws_vpc.onprem_vpc.id
  cidr_block              = "192.168.1.0/24"
  map_public_ip_on_launch = true
}

resource "aws_internet_gateway" "onprem_igw" {
  vpc_id = aws_vpc.onprem_vpc.id
}

resource "aws_route_table" "onprem_rt" {
  vpc_id = aws_vpc.onprem_vpc.id
}

resource "aws_route" "onprem_route" {
  route_table_id         = aws_route_table.onprem_rt.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.onprem_igw.id
}

resource "aws_route_table_association" "onprem_rta" {
  subnet_id      = aws_subnet.onprem_subnet.id
  route_table_id = aws_route_table.onprem_rt.id
}

# Security Groups
resource "aws_security_group" "aws_sg" {
  vpc_id = aws_vpc.aws_vpc.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_security_group" "onprem_sg" {
  vpc_id = aws_vpc.onprem_vpc.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# EC2 Instances
resource "aws_instance" "aws_instance" {
  ami                    = data.aws_ami.amazon_linux_2023.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.aws_subnet.id
  vpc_security_group_ids = [aws_security_group.aws_sg.id]

  tags = {
    Name = "${var.environment_name}-AWS-Instance"
  }
}

resource "aws_instance" "onprem_instance" {
  ami                    = data.aws_ami.amazon_linux_2023.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.onprem_subnet.id
  vpc_security_group_ids = [aws_security_group.onprem_sg.id]

  tags = {
    Name = "${var.environment_name}-OnPrem-Instance"
  }
}

# VPN Gateway
resource "aws_vpn_gateway" "vgw" {
  vpc_id = aws_vpc.aws_vpc.id

  tags = {
    Name = "${var.environment_name}-VGW"
  }
}

resource "aws_vpn_gateway_route_propagation" "vpn_propagation" {
  vpn_gateway_id = aws_vpn_gateway.vgw.id
  route_table_id = aws_route_table.aws_rt.id
}

# Customer Gateway
resource "aws_customer_gateway" "cgw" {
  bgp_asn    = 65000
  ip_address = aws_instance.onprem_instance.public_ip
  type       = "ipsec.1"

  tags = {
    Name = "${var.environment_name}-CGW"
  }
}

# VPN Connection
resource "aws_vpn_connection" "vpn" {
  vpn_gateway_id      = aws_vpn_gateway.vgw.id
  customer_gateway_id = aws_customer_gateway.cgw.id
  type                = "ipsec.1"
  static_routes_only  = true

  tags = {
    Name = "${var.environment_name}-VPN"
  }
}

resource "aws_vpn_connection_route" "vpn_route" {
  vpn_connection_id      = aws_vpn_connection.vpn.id
  destination_cidr_block = var.onprem_vpc_cidr
}
