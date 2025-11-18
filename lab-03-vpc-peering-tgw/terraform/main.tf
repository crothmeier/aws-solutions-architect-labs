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

# Data sources
data "aws_availability_zones" "available" {
  state = "available"
}

data "aws_ami" "amazon_linux_2023" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }
}

# ===== VPC A (Development) =====
resource "aws_vpc" "vpc_a" {
  cidr_block           = var.vpc_a_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags = {
    Name = "${var.environment_name}-VPC-A-Dev"
    Lab  = "Lab03"
  }
}

resource "aws_subnet" "subnet_a" {
  vpc_id                  = aws_vpc.vpc_a.id
  cidr_block              = "10.1.1.0/24"
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true
  tags = {
    Name = "${var.environment_name}-Subnet-A"
  }
}

resource "aws_internet_gateway" "igw_a" {
  vpc_id = aws_vpc.vpc_a.id
  tags = {
    Name = "${var.environment_name}-IGW-A"
  }
}

resource "aws_route_table" "rt_a" {
  vpc_id = aws_vpc.vpc_a.id
  tags = {
    Name = "${var.environment_name}-RT-A"
  }
}

resource "aws_route" "route_a_internet" {
  route_table_id         = aws_route_table.rt_a.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw_a.id
}

resource "aws_route_table_association" "rta_a" {
  subnet_id      = aws_subnet.subnet_a.id
  route_table_id = aws_route_table.rt_a.id
}

resource "aws_security_group" "sg_a" {
  name        = "${var.environment_name}-SG-A"
  description = "Security group for VPC A"
  vpc_id      = aws_vpc.vpc_a.id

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
    cidr_blocks = ["10.0.0.0/8"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.environment_name}-SG-A"
  }
}

resource "aws_instance" "instance_a" {
  ami           = data.aws_ami.amazon_linux_2023.id
  instance_type = var.instance_type
  subnet_id     = aws_subnet.subnet_a.id
  vpc_security_group_ids = [aws_security_group.sg_a.id]

  user_data = <<-EOF
              #!/bin/bash
              yum update -y
              echo "VPC A - Development Environment" > /etc/motd
              hostnamectl set-hostname vpc-a-dev
              EOF

  tags = {
    Name = "${var.environment_name}-Instance-A"
  }
}

# ===== VPC B (Production) =====
resource "aws_vpc" "vpc_b" {
  cidr_block           = var.vpc_b_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags = {
    Name = "${var.environment_name}-VPC-B-Prod"
    Lab  = "Lab03"
  }
}

resource "aws_subnet" "subnet_b" {
  vpc_id                  = aws_vpc.vpc_b.id
  cidr_block              = "10.2.1.0/24"
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true
  tags = {
    Name = "${var.environment_name}-Subnet-B"
  }
}

resource "aws_internet_gateway" "igw_b" {
  vpc_id = aws_vpc.vpc_b.id
  tags = {
    Name = "${var.environment_name}-IGW-B"
  }
}

resource "aws_route_table" "rt_b" {
  vpc_id = aws_vpc.vpc_b.id
  tags = {
    Name = "${var.environment_name}-RT-B"
  }
}

resource "aws_route" "route_b_internet" {
  route_table_id         = aws_route_table.rt_b.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw_b.id
}

resource "aws_route_table_association" "rta_b" {
  subnet_id      = aws_subnet.subnet_b.id
  route_table_id = aws_route_table.rt_b.id
}

resource "aws_security_group" "sg_b" {
  name        = "${var.environment_name}-SG-B"
  description = "Security group for VPC B"
  vpc_id      = aws_vpc.vpc_b.id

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
    cidr_blocks = ["10.0.0.0/8"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.environment_name}-SG-B"
  }
}

resource "aws_instance" "instance_b" {
  ami           = data.aws_ami.amazon_linux_2023.id
  instance_type = var.instance_type
  subnet_id     = aws_subnet.subnet_b.id
  vpc_security_group_ids = [aws_security_group.sg_b.id]

  user_data = <<-EOF
              #!/bin/bash
              yum update -y
              echo "VPC B - Production Environment" > /etc/motd
              hostnamectl set-hostname vpc-b-prod
              EOF

  tags = {
    Name = "${var.environment_name}-Instance-B"
  }
}

# ===== VPC C (Shared Services) =====
resource "aws_vpc" "vpc_c" {
  cidr_block           = var.vpc_c_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags = {
    Name = "${var.environment_name}-VPC-C-Shared"
    Lab  = "Lab03"
  }
}

resource "aws_subnet" "subnet_c" {
  vpc_id                  = aws_vpc.vpc_c.id
  cidr_block              = "10.3.1.0/24"
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true
  tags = {
    Name = "${var.environment_name}-Subnet-C"
  }
}

resource "aws_internet_gateway" "igw_c" {
  vpc_id = aws_vpc.vpc_c.id
  tags = {
    Name = "${var.environment_name}-IGW-C"
  }
}

resource "aws_route_table" "rt_c" {
  vpc_id = aws_vpc.vpc_c.id
  tags = {
    Name = "${var.environment_name}-RT-C"
  }
}

resource "aws_route" "route_c_internet" {
  route_table_id         = aws_route_table.rt_c.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw_c.id
}

resource "aws_route_table_association" "rta_c" {
  subnet_id      = aws_subnet.subnet_c.id
  route_table_id = aws_route_table.rt_c.id
}

resource "aws_security_group" "sg_c" {
  name        = "${var.environment_name}-SG-C"
  description = "Security group for VPC C"
  vpc_id      = aws_vpc.vpc_c.id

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
    cidr_blocks = ["10.0.0.0/8"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.environment_name}-SG-C"
  }
}

resource "aws_instance" "instance_c" {
  ami           = data.aws_ami.amazon_linux_2023.id
  instance_type = var.instance_type
  subnet_id     = aws_subnet.subnet_c.id
  vpc_security_group_ids = [aws_security_group.sg_c.id]

  user_data = <<-EOF
              #!/bin/bash
              yum update -y
              echo "VPC C - Shared Services" > /etc/motd
              hostnamectl set-hostname vpc-c-shared
              EOF

  tags = {
    Name = "${var.environment_name}-Instance-C"
  }
}

# ===== VPC Peering =====
resource "aws_vpc_peering_connection" "peering_ab" {
  count       = var.deployment_type != "TransitGateway" ? 1 : 0
  vpc_id      = aws_vpc.vpc_a.id
  peer_vpc_id = aws_vpc.vpc_b.id
  auto_accept = true
  tags = {
    Name = "${var.environment_name}-Peering-A-B"
  }
}

resource "aws_vpc_peering_connection" "peering_ac" {
  count       = var.deployment_type != "TransitGateway" ? 1 : 0
  vpc_id      = aws_vpc.vpc_a.id
  peer_vpc_id = aws_vpc.vpc_c.id
  auto_accept = true
  tags = {
    Name = "${var.environment_name}-Peering-A-C"
  }
}

resource "aws_vpc_peering_connection" "peering_bc" {
  count       = var.deployment_type != "TransitGateway" ? 1 : 0
  vpc_id      = aws_vpc.vpc_b.id
  peer_vpc_id = aws_vpc.vpc_c.id
  auto_accept = true
  tags = {
    Name = "${var.environment_name}-Peering-B-C"
  }
}

# Peering routes
resource "aws_route" "route_a_to_b" {
  count                     = var.deployment_type != "TransitGateway" ? 1 : 0
  route_table_id            = aws_route_table.rt_a.id
  destination_cidr_block    = var.vpc_b_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.peering_ab[0].id
}

resource "aws_route" "route_a_to_c" {
  count                     = var.deployment_type != "TransitGateway" ? 1 : 0
  route_table_id            = aws_route_table.rt_a.id
  destination_cidr_block    = var.vpc_c_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.peering_ac[0].id
}

resource "aws_route" "route_b_to_a" {
  count                     = var.deployment_type != "TransitGateway" ? 1 : 0
  route_table_id            = aws_route_table.rt_b.id
  destination_cidr_block    = var.vpc_a_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.peering_ab[0].id
}

resource "aws_route" "route_b_to_c" {
  count                     = var.deployment_type != "TransitGateway" ? 1 : 0
  route_table_id            = aws_route_table.rt_b.id
  destination_cidr_block    = var.vpc_c_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.peering_bc[0].id
}

resource "aws_route" "route_c_to_a" {
  count                     = var.deployment_type != "TransitGateway" ? 1 : 0
  route_table_id            = aws_route_table.rt_c.id
  destination_cidr_block    = var.vpc_a_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.peering_ac[0].id
}

resource "aws_route" "route_c_to_b" {
  count                     = var.deployment_type != "TransitGateway" ? 1 : 0
  route_table_id            = aws_route_table.rt_c.id
  destination_cidr_block    = var.vpc_b_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.peering_bc[0].id
}

# ===== Transit Gateway =====
resource "aws_ec2_transit_gateway" "tgw" {
  count                           = var.deployment_type != "VPCPeering" ? 1 : 0
  description                     = "${var.environment_name} Transit Gateway"
  default_route_table_association = "enable"
  default_route_table_propagation = "enable"
  dns_support                     = "enable"
  vpn_ecn_support                 = "enable"

  tags = {
    Name = "${var.environment_name}-TGW"
    Lab  = "Lab03"
  }
}

resource "aws_ec2_transit_gateway_vpc_attachment" "tgw_attach_a" {
  count              = var.deployment_type != "VPCPeering" ? 1 : 0
  transit_gateway_id = aws_ec2_transit_gateway.tgw[0].id
  vpc_id             = aws_vpc.vpc_a.id
  subnet_ids         = [aws_subnet.subnet_a.id]

  tags = {
    Name = "${var.environment_name}-TGW-Attach-A"
  }
}

resource "aws_ec2_transit_gateway_vpc_attachment" "tgw_attach_b" {
  count              = var.deployment_type != "VPCPeering" ? 1 : 0
  transit_gateway_id = aws_ec2_transit_gateway.tgw[0].id
  vpc_id             = aws_vpc.vpc_b.id
  subnet_ids         = [aws_subnet.subnet_b.id]

  tags = {
    Name = "${var.environment_name}-TGW-Attach-B"
  }
}

resource "aws_ec2_transit_gateway_vpc_attachment" "tgw_attach_c" {
  count              = var.deployment_type != "VPCPeering" ? 1 : 0
  transit_gateway_id = aws_ec2_transit_gateway.tgw[0].id
  vpc_id             = aws_vpc.vpc_c.id
  subnet_ids         = [aws_subnet.subnet_c.id]

  tags = {
    Name = "${var.environment_name}-TGW-Attach-C"
  }
}

# TGW routes
resource "aws_route" "tgw_route_a" {
  count                  = var.deployment_type != "VPCPeering" ? 1 : 0
  route_table_id         = aws_route_table.rt_a.id
  destination_cidr_block = "10.0.0.0/8"
  transit_gateway_id     = aws_ec2_transit_gateway.tgw[0].id

  depends_on = [aws_ec2_transit_gateway_vpc_attachment.tgw_attach_a]
}

resource "aws_route" "tgw_route_b" {
  count                  = var.deployment_type != "VPCPeering" ? 1 : 0
  route_table_id         = aws_route_table.rt_b.id
  destination_cidr_block = "10.0.0.0/8"
  transit_gateway_id     = aws_ec2_transit_gateway.tgw[0].id

  depends_on = [aws_ec2_transit_gateway_vpc_attachment.tgw_attach_b]
}

resource "aws_route" "tgw_route_c" {
  count                  = var.deployment_type != "VPCPeering" ? 1 : 0
  route_table_id         = aws_route_table.rt_c.id
  destination_cidr_block = "10.0.0.0/8"
  transit_gateway_id     = aws_ec2_transit_gateway.tgw[0].id

  depends_on = [aws_ec2_transit_gateway_vpc_attachment.tgw_attach_c]
}
