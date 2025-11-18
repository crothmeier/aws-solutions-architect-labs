output "function_arn" { value = aws_lambda_function.process_event.arn }
output "rule_arn" { value = aws_cloudwatch_event_rule.ec2_state.arn }
