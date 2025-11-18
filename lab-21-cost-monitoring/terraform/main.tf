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

# Data source for AWS account ID
data "aws_caller_identity" "current" {}

# SNS Topic for Budget Alerts
resource "aws_sns_topic" "budget_alerts" {
  name         = "${var.project_name}-Budget-Alerts"
  display_name = "AWS Budget Alert Notifications"

  tags = {
    Name        = "${var.project_name}-Budget-Alerts"
    Lab         = var.project_name
    Environment = "Monitoring"
  }
}

resource "aws_sns_topic_subscription" "budget_alerts_email" {
  topic_arn = aws_sns_topic.budget_alerts.arn
  protocol  = "email"
  endpoint  = var.email_address
}

# SNS Topic for CloudWatch Billing Alarms
resource "aws_sns_topic" "billing_alerts" {
  name         = "${var.project_name}-Billing-Alerts"
  display_name = "AWS Billing Alert Notifications"

  tags = {
    Name        = "${var.project_name}-Billing-Alerts"
    Lab         = var.project_name
    Environment = "Monitoring"
  }
}

resource "aws_sns_topic_subscription" "billing_alerts_email" {
  topic_arn = aws_sns_topic.billing_alerts.arn
  protocol  = "email"
  endpoint  = var.email_address
}

# SNS Topic for Cost Reports
resource "aws_sns_topic" "cost_reports" {
  name         = "${var.project_name}-Cost-Reports"
  display_name = "AWS Cost Report Notifications"

  tags = {
    Name = "${var.project_name}-Cost-Reports"
    Lab  = var.project_name
  }
}

resource "aws_sns_topic_subscription" "cost_reports_email" {
  topic_arn = aws_sns_topic.cost_reports.arn
  protocol  = "email"
  endpoint  = var.email_address
}

# CloudWatch Billing Alarm - Warning
resource "aws_cloudwatch_metric_alarm" "billing_warning" {
  alarm_name          = "${var.project_name}-Billing-Warning"
  alarm_description   = "Billing alarm - Warning threshold at $${var.warning_threshold}"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "EstimatedCharges"
  namespace           = "AWS/Billing"
  period              = 21600 # 6 hours
  statistic           = "Maximum"
  threshold           = var.warning_threshold
  alarm_actions       = [aws_sns_topic.billing_alerts.arn]
  treat_missing_data  = "notBreaching"

  dimensions = {
    Currency = "USD"
  }

  tags = {
    Name = "${var.project_name}-Billing-Warning"
    Lab  = var.project_name
  }
}

# CloudWatch Billing Alarm - Critical
resource "aws_cloudwatch_metric_alarm" "billing_critical" {
  alarm_name          = "${var.project_name}-Billing-Critical"
  alarm_description   = "Billing alarm - Critical threshold at $${var.critical_threshold}"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "EstimatedCharges"
  namespace           = "AWS/Billing"
  period              = 21600 # 6 hours
  statistic           = "Maximum"
  threshold           = var.critical_threshold
  alarm_actions       = [aws_sns_topic.billing_alerts.arn]
  treat_missing_data  = "notBreaching"

  dimensions = {
    Currency = "USD"
  }

  tags = {
    Name = "${var.project_name}-Billing-Critical"
    Lab  = var.project_name
  }
}

# CloudWatch Billing Alarm - Emergency
resource "aws_cloudwatch_metric_alarm" "billing_emergency" {
  alarm_name          = "${var.project_name}-Billing-Emergency"
  alarm_description   = "Billing alarm - Emergency threshold at $${var.emergency_threshold}"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "EstimatedCharges"
  namespace           = "AWS/Billing"
  period              = 21600 # 6 hours
  statistic           = "Maximum"
  threshold           = var.emergency_threshold
  alarm_actions       = [aws_sns_topic.billing_alerts.arn]
  treat_missing_data  = "notBreaching"

  dimensions = {
    Currency = "USD"
  }

  tags = {
    Name = "${var.project_name}-Billing-Emergency"
    Lab  = var.project_name
  }
}

# IAM Role for Lambda Functions
resource "aws_iam_role" "cost_report_lambda" {
  name = "${var.project_name}-CostReport-Lambda-Role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = {
    Name = "${var.project_name}-CostReport-Lambda-Role"
    Lab  = var.project_name
  }
}

# IAM Policy for Cost Explorer Access
resource "aws_iam_role_policy" "cost_explorer_access" {
  name = "CostExplorerAccess"
  role = aws_iam_role.cost_report_lambda.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ce:GetCostAndUsage",
          "ce:GetCostForecast",
          "ce:GetTags",
          "ce:GetReservationUtilization",
          "ce:GetSavingsPlansUtilization"
        ]
        Resource = "*"
      }
    ]
  })
}

# IAM Policy for SNS Publish
resource "aws_iam_role_policy" "sns_publish" {
  name = "SNSPublish"
  role = aws_iam_role.cost_report_lambda.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "sns:Publish"
        ]
        Resource = [
          aws_sns_topic.cost_reports.arn
        ]
      }
    ]
  })
}

# Attach AWSLambdaBasicExecutionRole
resource "aws_iam_role_policy_attachment" "lambda_basic" {
  role       = aws_iam_role.cost_report_lambda.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# Lambda Function for Daily Cost Report
resource "aws_lambda_function" "daily_cost_report" {
  filename         = data.archive_file.daily_cost_report.output_path
  function_name    = "${var.project_name}-Daily-Cost-Report"
  role             = aws_iam_role.cost_report_lambda.arn
  handler          = "index.lambda_handler"
  source_code_hash = data.archive_file.daily_cost_report.output_base64sha256
  runtime          = "python3.11"
  timeout          = 60

  environment {
    variables = {
      SNS_TOPIC_ARN = aws_sns_topic.cost_reports.arn
    }
  }

  tags = {
    Name = "${var.project_name}-Daily-Cost-Report"
    Lab  = var.project_name
  }
}

# Lambda source code archive for daily report
data "archive_file" "daily_cost_report" {
  type        = "zip"
  output_path = "${path.module}/daily_cost_report.zip"

  source {
    content  = file("${path.module}/lambda/daily_cost_report.py")
    filename = "index.py"
  }
}

# Lambda Function for Weekly Cost Summary
resource "aws_lambda_function" "weekly_cost_summary" {
  filename         = data.archive_file.weekly_cost_summary.output_path
  function_name    = "${var.project_name}-Weekly-Cost-Summary"
  role             = aws_iam_role.cost_report_lambda.arn
  handler          = "index.lambda_handler"
  source_code_hash = data.archive_file.weekly_cost_summary.output_base64sha256
  runtime          = "python3.11"
  timeout          = 90

  environment {
    variables = {
      SNS_TOPIC_ARN = aws_sns_topic.cost_reports.arn
    }
  }

  tags = {
    Name = "${var.project_name}-Weekly-Cost-Summary"
    Lab  = var.project_name
  }
}

# Lambda source code archive for weekly summary
data "archive_file" "weekly_cost_summary" {
  type        = "zip"
  output_path = "${path.module}/weekly_cost_summary.zip"

  source {
    content  = file("${path.module}/lambda/weekly_cost_summary.py")
    filename = "index.py"
  }
}

# EventBridge Rule for Daily Cost Report
resource "aws_cloudwatch_event_rule" "daily_cost_report" {
  name                = "${var.project_name}-Daily-Cost-Report-Schedule"
  description         = "Trigger daily cost report at 9 AM UTC"
  schedule_expression = "cron(0 9 * * ? *)"

  tags = {
    Name = "${var.project_name}-Daily-Cost-Report-Schedule"
    Lab  = var.project_name
  }
}

resource "aws_cloudwatch_event_target" "daily_cost_report" {
  rule      = aws_cloudwatch_event_rule.daily_cost_report.name
  target_id = "DailyCostReportTarget"
  arn       = aws_lambda_function.daily_cost_report.arn
}

resource "aws_lambda_permission" "daily_cost_report" {
  statement_id  = "AllowExecutionFromEventBridge"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.daily_cost_report.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.daily_cost_report.arn
}

# EventBridge Rule for Weekly Cost Summary
resource "aws_cloudwatch_event_rule" "weekly_cost_summary" {
  name                = "${var.project_name}-Weekly-Cost-Summary-Schedule"
  description         = "Trigger weekly cost summary every Monday at 9 AM UTC"
  schedule_expression = "cron(0 9 ? * MON *)"

  tags = {
    Name = "${var.project_name}-Weekly-Cost-Summary-Schedule"
    Lab  = var.project_name
  }
}

resource "aws_cloudwatch_event_target" "weekly_cost_summary" {
  rule      = aws_cloudwatch_event_rule.weekly_cost_summary.name
  target_id = "WeeklyCostSummaryTarget"
  arn       = aws_lambda_function.weekly_cost_summary.arn
}

resource "aws_lambda_permission" "weekly_cost_summary" {
  statement_id  = "AllowExecutionFromEventBridge"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.weekly_cost_summary.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.weekly_cost_summary.arn
}

# AWS Budgets (Note: Terraform support for budgets is limited)
resource "aws_budgets_budget" "monthly_budget" {
  name              = "${var.project_name}-Monthly-Budget"
  budget_type       = "COST"
  limit_amount      = tostring(var.monthly_budget_limit)
  limit_unit        = "USD"
  time_period_start = "2024-01-01_00:00"
  time_unit         = "MONTHLY"

  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 50
    threshold_type             = "PERCENTAGE"
    notification_type          = "FORECASTED"
    subscriber_email_addresses = [var.email_address]
  }

  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 80
    threshold_type             = "PERCENTAGE"
    notification_type          = "FORECASTED"
    subscriber_email_addresses = [var.email_address]
  }

  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 100
    threshold_type             = "PERCENTAGE"
    notification_type          = "ACTUAL"
    subscriber_email_addresses = [var.email_address]
  }

  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 120
    threshold_type             = "PERCENTAGE"
    notification_type          = "ACTUAL"
    subscriber_email_addresses = [var.email_address]
  }
}

resource "aws_budgets_budget" "ec2_budget" {
  name              = "${var.project_name}-EC2-Budget"
  budget_type       = "COST"
  limit_amount      = tostring(var.ec2_budget_limit)
  limit_unit        = "USD"
  time_period_start = "2024-01-01_00:00"
  time_unit         = "MONTHLY"

  cost_filter {
    name = "Service"
    values = [
      "Amazon Elastic Compute Cloud - Compute"
    ]
  }

  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 80
    threshold_type             = "PERCENTAGE"
    notification_type          = "FORECASTED"
    subscriber_email_addresses = [var.email_address]
  }

  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 100
    threshold_type             = "PERCENTAGE"
    notification_type          = "ACTUAL"
    subscriber_email_addresses = [var.email_address]
  }
}

resource "aws_budgets_budget" "project_budget" {
  name              = "${var.project_name}-Project-Budget"
  budget_type       = "COST"
  limit_amount      = tostring(var.project_budget_limit)
  limit_unit        = "USD"
  time_period_start = "2024-01-01_00:00"
  time_unit         = "MONTHLY"

  cost_filter {
    name = "TagKeyValue"
    values = [
      "user:Project$${var.project_name}"
    ]
  }

  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 90
    threshold_type             = "PERCENTAGE"
    notification_type          = "FORECASTED"
    subscriber_email_addresses = [var.email_address]
  }

  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 100
    threshold_type             = "PERCENTAGE"
    notification_type          = "ACTUAL"
    subscriber_email_addresses = [var.email_address]
  }
}
