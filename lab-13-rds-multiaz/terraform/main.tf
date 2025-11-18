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
  default_tags {
    tags = {
      Environment = var.environment_name
      ManagedBy   = "Terraform"
      Lab         = "13-RDS-MultiAZ"
    }
  }
}

data "aws_availability_zones" "available" {
  state = "available"
}

# VPC
resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags                 = { Name = "${var.environment_name}-VPC" }
}

# Subnets
resource "aws_subnet" "private" {
  count             = 3
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.${count.index + 1}.0/24"
  availability_zone = data.aws_availability_zones.available.names[count.index]
  tags              = { Name = "${var.environment_name}-Private-Subnet-${count.index + 1}" }
}

# DB Subnet Group
resource "aws_db_subnet_group" "main" {
  name       = "${lower(var.environment_name)}-db-subnet-group"
  subnet_ids = aws_subnet.private[*].id
  tags       = { Name = "${var.environment_name}-DB-Subnet-Group" }
}

# Security Group
resource "aws_security_group" "db" {
  name        = "${var.environment_name}-DB-SG"
  description = "Security group for RDS"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port   = var.engine == "mysql" ? 3306 : 5432
    to_port     = var.engine == "mysql" ? 3306 : 5432
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
  }

  tags = { Name = "${var.environment_name}-DB-SG" }
}

# KMS Key
resource "aws_kms_key" "db" {
  description             = "KMS key for RDS encryption"
  enable_key_rotation     = true
  deletion_window_in_days = 10
  tags                    = { Name = "${var.environment_name}-RDS-Key" }
}

# Primary RDS Instance
resource "aws_db_instance" "primary" {
  identifier     = "${lower(var.environment_name)}-primary-db"
  engine         = var.engine
  engine_version = var.engine == "mysql" ? "8.0.35" : "14.10"
  instance_class = var.db_instance_class

  allocated_storage     = 100
  storage_type          = "gp3"
  storage_encrypted     = true
  kms_key_id            = aws_kms_key.db.arn

  db_name  = var.engine == "mysql" ? "mydb" : "postgres"
  username = "admin"
  password = var.db_password

  multi_az               = true
  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.db.id]
  publicly_accessible    = false

  backup_retention_period      = 7
  backup_window                = "03:00-04:00"
  maintenance_window           = "mon:04:00-mon:05:00"
  enabled_cloudwatch_logs_exports = var.engine == "mysql" ? ["error", "general", "slowquery"] : ["postgresql"]

  deletion_protection = false
  skip_final_snapshot = true

  tags = { Name = "${var.environment_name}-Primary-DB" }
}

# Read Replicas
resource "aws_db_instance" "replica" {
  count              = 2
  identifier         = "${lower(var.environment_name)}-read-replica-${count.index + 1}"
  replicate_source_db = aws_db_instance.primary.identifier
  instance_class     = "db.t3.small"
  publicly_accessible = false
  skip_final_snapshot = true

  tags = { Name = "${var.environment_name}-Read-Replica-${count.index + 1}" }
}
