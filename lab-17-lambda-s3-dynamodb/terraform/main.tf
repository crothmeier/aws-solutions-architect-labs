terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    archive = {
      source  = "hashicorp/archive"
      version = "~> 2.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

data "aws_caller_identity" "current" {}

# S3 Buckets
resource "aws_s3_bucket" "upload" {
  bucket = "${var.environment_name}-upload-${data.aws_caller_identity.current.account_id}"
  tags   = merge(var.tags, { Name = "${var.environment_name}-Upload-Bucket" })
}

resource "aws_s3_bucket_versioning" "upload" {
  bucket = aws_s3_bucket.upload.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "upload" {
  bucket = aws_s3_bucket.upload.id
  rule {
    id     = "transition-to-ia"
    status = "Enabled"
    transition {
      days          = 30
      storage_class = "STANDARD_IA"
    }
  }
}

resource "aws_s3_bucket" "processed" {
  bucket = "${var.environment_name}-processed-${data.aws_caller_identity.current.account_id}"
  tags   = merge(var.tags, { Name = "${var.environment_name}-Processed-Bucket" })
}

# DynamoDB Table
resource "aws_dynamodb_table" "file_metadata" {
  name           = "${var.environment_name}-FileMetadata"
  billing_mode   = "PAY_PER_REQUEST"
  hash_key       = "fileId"
  stream_enabled = true
  stream_view_type = "NEW_AND_OLD_IMAGES"

  attribute {
    name = "fileId"
    type = "S"
  }

  attribute {
    name = "uploadTimestamp"
    type = "S"
  }

  attribute {
    name = "fileType"
    type = "S"
  }

  global_secondary_index {
    name            = "TimestampIndex"
    hash_key        = "uploadTimestamp"
    projection_type = "ALL"
  }

  global_secondary_index {
    name            = "FileTypeIndex"
    hash_key        = "fileType"
    projection_type = "ALL"
  }

  point_in_time_recovery {
    enabled = true
  }

  tags = merge(var.tags, { Name = "${var.environment_name}-FileMetadata" })
}

# SQS Dead Letter Queue
resource "aws_sqs_queue" "dlq" {
  name                      = "${var.environment_name}-DLQ"
  message_retention_seconds = 1209600
  tags                      = merge(var.tags, { Name = "${var.environment_name}-DLQ" })
}

# SNS Topic
resource "aws_sns_topic" "error_alerts" {
  name         = "${var.environment_name}-Error-Alerts"
  display_name = "File Processing Error Alerts"
  tags         = merge(var.tags, { Name = "${var.environment_name}-Error-SNS" })
}

# IAM Role for Lambda
resource "aws_iam_role" "lambda_execution" {
  name = "${var.environment_name}-Lambda-Role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "lambda.amazonaws.com"
      }
    }]
  })

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "lambda_basic" {
  role       = aws_iam_role.lambda_execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy" "lambda_s3" {
  name = "S3Access"
  role = aws_iam_role.lambda_execution.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = ["s3:GetObject", "s3:PutObject"]
      Resource = ["${aws_s3_bucket.upload.arn}/*", "${aws_s3_bucket.processed.arn}/*"]
    }]
  })
}

resource "aws_iam_role_policy" "lambda_dynamodb" {
  name = "DynamoDBAccess"
  role = aws_iam_role.lambda_execution.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["dynamodb:PutItem", "dynamodb:GetItem", "dynamodb:Query"]
      Resource = [aws_dynamodb_table.file_metadata.arn, "${aws_dynamodb_table.file_metadata.arn}/index/*"]
    }]
  })
}

resource "aws_iam_role_policy" "lambda_sqs_sns" {
  name = "SQSSNSAccess"
  role = aws_iam_role.lambda_execution.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["sqs:SendMessage"]
        Resource = [aws_sqs_queue.dlq.arn]
      },
      {
        Effect   = "Allow"
        Action   = ["sns:Publish"]
        Resource = [aws_sns_topic.error_alerts.arn]
      }
    ]
  })
}

# Lambda Function
data "archive_file" "process_upload" {
  type        = "zip"
  output_path = "${path.module}/process_upload.zip"

  source {
    content  = file("${path.module}/../cloudformation/template.yaml")
    filename = "index.py"
  }
}

resource "aws_lambda_function" "process_upload" {
  filename                       = data.archive_file.process_upload.output_path
  function_name                  = "${var.environment_name}-ProcessUpload"
  role                          = aws_iam_role.lambda_execution.arn
  handler                       = "index.lambda_handler"
  source_code_hash              = data.archive_file.process_upload.output_base64sha256
  runtime                       = var.lambda_runtime
  timeout                       = 300
  memory_size                   = 512
  reserved_concurrent_executions = var.reserved_concurrent_executions

  environment {
    variables = {
      METADATA_TABLE   = aws_dynamodb_table.file_metadata.name
      PROCESSED_BUCKET = aws_s3_bucket.processed.id
      ERROR_TOPIC_ARN  = aws_sns_topic.error_alerts.arn
    }
  }

  dead_letter_config {
    target_arn = aws_sqs_queue.dlq.arn
  }

  tags = merge(var.tags, { Name = "${var.environment_name}-ProcessUpload" })
}

# S3 Event Notification
resource "aws_s3_bucket_notification" "upload_notification" {
  bucket = aws_s3_bucket.upload.id

  lambda_function {
    lambda_function_arn = aws_lambda_function.process_upload.arn
    events              = ["s3:ObjectCreated:*"]
    filter_prefix       = "uploads/"
  }

  depends_on = [aws_lambda_permission.s3_invoke]
}

resource "aws_lambda_permission" "s3_invoke" {
  statement_id  = "AllowS3Invoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.process_upload.function_name
  principal     = "s3.amazonaws.com"
  source_arn    = aws_s3_bucket.upload.arn
}
