terraform {
  required_providers { aws = { source = "hashicorp/aws", version = "~> 5.0" } }
}

provider "aws" { region = var.aws_region }

data "aws_caller_identity" "current" {}

# Cognito User Pool
resource "aws_cognito_user_pool" "main" {
  name = "${var.environment_name}-Users"
  auto_verified_attributes = ["email"]
  username_attributes      = ["email"]
  tags                     = var.tags
}

resource "aws_cognito_user_pool_client" "main" {
  name                         = "${var.environment_name}-WebClient"
  user_pool_id                 = aws_cognito_user_pool.main.id
  explicit_auth_flows          = ["ALLOW_USER_PASSWORD_AUTH", "ALLOW_REFRESH_TOKEN_AUTH"]
  generate_secret              = false
}

# DynamoDB Tables
resource "aws_dynamodb_table" "tasks" {
  name         = "${var.environment_name}-Tasks"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "taskId"

  attribute {
    name = "taskId"
    type = "S"
  }

  attribute {
    name = "userId"
    type = "S"
  }

  global_secondary_index {
    name            = "UserIdIndex"
    hash_key        = "userId"
    projection_type = "ALL"
  }

  tags = var.tags
}

# S3 Website Bucket
resource "aws_s3_bucket" "website" {
  bucket = "${var.environment_name}-website-${data.aws_caller_identity.current.account_id}"
  tags   = var.tags
}

resource "aws_s3_bucket_website_configuration" "website" {
  bucket = aws_s3_bucket.website.id
  index_document { suffix = "index.html" }
  error_document { key = "error.html" }
}

# API Gateway (simplified for Terraform)
resource "aws_api_gateway_rest_api" "main" {
  name        = "${var.environment_name}-API"
  description = "Task Management API"
  tags        = var.tags
}

resource "aws_api_gateway_deployment" "main" {
  rest_api_id = aws_api_gateway_rest_api.main.id
  triggers = { redeployment = timestamp() }
  lifecycle { create_before_destroy = true }
}

resource "aws_api_gateway_stage" "prod" {
  deployment_id = aws_api_gateway_deployment.main.id
  rest_api_id   = aws_api_gateway_rest_api.main.id
  stage_name    = "prod"
  tags          = var.tags
}
