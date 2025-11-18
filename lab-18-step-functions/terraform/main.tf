terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.0" }
  }
}

provider "aws" {
  region = var.aws_region
}

data "aws_caller_identity" "current" {}

resource "aws_iam_role" "sfn_role" {
  name = "${var.environment_name}-SFN-Role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{ Effect = "Allow", Principal = { Service = "states.amazonaws.com" }, Action = "sts:AssumeRole" }]
  })
}

resource "aws_sfn_state_machine" "order_processing" {
  name     = "${var.environment_name}-OrderProcessing"
  role_arn = aws_iam_role.sfn_role.arn
  definition = jsonencode({
    Comment = "Simple order workflow"
    StartAt = "ValidateOrder"
    States = {
      ValidateOrder = { Type = "Pass", End = true }
    }
  })
  tags = var.tags
}
