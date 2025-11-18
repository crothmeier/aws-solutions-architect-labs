output "upload_bucket_name" {
  description = "Upload S3 bucket name"
  value       = aws_s3_bucket.upload.id
}

output "processed_bucket_name" {
  description = "Processed S3 bucket name"
  value       = aws_s3_bucket.processed.id
}

output "table_name" {
  description = "DynamoDB table name"
  value       = aws_dynamodb_table.file_metadata.name
}

output "lambda_function_arn" {
  description = "Process upload Lambda ARN"
  value       = aws_lambda_function.process_upload.arn
}

output "dlq_url" {
  description = "Dead Letter Queue URL"
  value       = aws_sqs_queue.dlq.url
}

output "test_command" {
  description = "Test upload command"
  value       = "echo '{\"test\":\"data\"}' > test.json && aws s3 cp test.json s3://${aws_s3_bucket.upload.id}/uploads/test.json"
}
