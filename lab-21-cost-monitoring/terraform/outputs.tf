output "budget_alert_topic_arn" {
  description = "SNS Topic ARN for Budget Alerts"
  value       = aws_sns_topic.budget_alerts.arn
}

output "billing_alert_topic_arn" {
  description = "SNS Topic ARN for Billing Alerts"
  value       = aws_sns_topic.billing_alerts.arn
}

output "cost_report_topic_arn" {
  description = "SNS Topic ARN for Cost Reports"
  value       = aws_sns_topic.cost_reports.arn
}

output "daily_cost_report_function_arn" {
  description = "Daily Cost Report Lambda Function ARN"
  value       = aws_lambda_function.daily_cost_report.arn
}

output "weekly_cost_summary_function_arn" {
  description = "Weekly Cost Summary Lambda Function ARN"
  value       = aws_lambda_function.weekly_cost_summary.arn
}

output "billing_alarm_warning_name" {
  description = "CloudWatch Billing Alarm - Warning"
  value       = aws_cloudwatch_metric_alarm.billing_warning.alarm_name
}

output "billing_alarm_critical_name" {
  description = "CloudWatch Billing Alarm - Critical"
  value       = aws_cloudwatch_metric_alarm.billing_critical.alarm_name
}

output "billing_alarm_emergency_name" {
  description = "CloudWatch Billing Alarm - Emergency"
  value       = aws_cloudwatch_metric_alarm.billing_emergency.alarm_name
}

output "monthly_budget_name" {
  description = "Monthly Budget Name"
  value       = aws_budgets_budget.monthly_budget.name
}

output "ec2_budget_name" {
  description = "EC2 Budget Name"
  value       = aws_budgets_budget.ec2_budget.name
}

output "project_budget_name" {
  description = "Project Budget Name"
  value       = aws_budgets_budget.project_budget.name
}

output "next_steps" {
  description = "Next steps after deployment"
  value       = <<-EOT
    1. Confirm SNS email subscriptions (check your inbox)
    2. Review created budgets in AWS Budgets console
    3. Activate cost allocation tags in Billing console:
       - Go to AWS Billing Console > Cost Allocation Tags
       - Activate tags: Environment, Project, Owner, CostCenter
    4. Enable Cost Explorer if not already enabled
    5. Wait 24 hours for cost data to populate
    6. Test Lambda functions manually:
       aws lambda invoke --function-name ${aws_lambda_function.daily_cost_report.function_name} output.json
    7. Monitor your email for daily and weekly cost reports
  EOT
}

output "aws_console_links" {
  description = "Useful AWS Console links"
  value = {
    cost_explorer  = "https://console.aws.amazon.com/cost-management/home#/cost-explorer"
    budgets        = "https://console.aws.amazon.com/billing/home#/budgets"
    billing_alarms = "https://console.aws.amazon.com/cloudwatch/home?region=us-east-1#alarmsV2:"
    tags           = "https://console.aws.amazon.com/billing/home#/tags"
  }
}
