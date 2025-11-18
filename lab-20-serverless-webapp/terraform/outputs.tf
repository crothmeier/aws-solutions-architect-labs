output "api_url" { value = "${aws_api_gateway_stage.prod.invoke_url}" }
output "user_pool_id" { value = aws_cognito_user_pool.main.id }
output "user_pool_client_id" { value = aws_cognito_user_pool_client.main.id }
output "website_bucket" { value = aws_s3_bucket.website.id }
