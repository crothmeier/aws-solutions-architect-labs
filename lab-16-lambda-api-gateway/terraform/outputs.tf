output "api_url" {
  description = "API Gateway endpoint URL"
  value       = "${aws_api_gateway_stage.main.invoke_url}"
}

output "api_id" {
  description = "API Gateway ID"
  value       = aws_api_gateway_rest_api.main.id
}

output "api_key_id" {
  description = "API Key ID"
  value       = aws_api_gateway_api_key.main.id
}

output "api_key_value" {
  description = "API Key value (sensitive)"
  value       = aws_api_gateway_api_key.main.value
  sensitive   = true
}

output "users_table_name" {
  description = "DynamoDB Users table name"
  value       = aws_dynamodb_table.users.name
}

output "products_table_name" {
  description = "DynamoDB Products table name"
  value       = aws_dynamodb_table.products.name
}

output "orders_table_name" {
  description = "DynamoDB Orders table name"
  value       = aws_dynamodb_table.orders.name
}

output "get_users_function_name" {
  description = "GetUsers Lambda function name"
  value       = aws_lambda_function.get_users.function_name
}

output "get_users_function_arn" {
  description = "GetUsers Lambda function ARN"
  value       = aws_lambda_function.get_users.arn
}

output "create_user_function_name" {
  description = "CreateUser Lambda function name"
  value       = aws_lambda_function.create_user.function_name
}

output "create_user_function_arn" {
  description = "CreateUser Lambda function ARN"
  value       = aws_lambda_function.create_user.arn
}

output "sns_topic_arn" {
  description = "SNS Topic ARN for order notifications"
  value       = aws_sns_topic.order_notifications.arn
}

output "lambda_execution_role_arn" {
  description = "Lambda execution role ARN"
  value       = aws_iam_role.lambda_execution.arn
}

output "test_commands" {
  description = "Commands to test the API"
  value       = <<-EOT
    # Get API Key Value
    terraform output -raw api_key_value

    # Test GET /users (no auth required)
    curl -X GET ${aws_api_gateway_stage.main.invoke_url}/users

    # Test POST /users (API key required)
    curl -X POST ${aws_api_gateway_stage.main.invoke_url}/users \
      -H "x-api-key: $(terraform output -raw api_key_value)" \
      -H "Content-Type: application/json" \
      -d '{"name":"John Doe","email":"john@example.com"}'

    # Test GET /products
    curl -X GET ${aws_api_gateway_stage.main.invoke_url}/products
  EOT
}
