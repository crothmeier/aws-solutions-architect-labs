output "table_name" {
  description = "DynamoDB table name"
  value       = aws_dynamodb_table.users.name
}

output "table_arn" {
  description = "DynamoDB table ARN"
  value       = aws_dynamodb_table.users.arn
}

output "stream_arn" {
  description = "DynamoDB Streams ARN"
  value       = aws_dynamodb_table.users.stream_arn
}
