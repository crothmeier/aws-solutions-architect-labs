output "main_bucket_name" {
  description = "Name of the main S3 bucket"
  value       = aws_s3_bucket.main.id
}

output "main_bucket_arn" {
  description = "ARN of the main S3 bucket"
  value       = aws_s3_bucket.main.arn
}

output "main_bucket_url" {
  description = "URL of the main S3 bucket"
  value       = "https://${aws_s3_bucket.main.id}.s3.${var.aws_region}.amazonaws.com"
}

output "archive_bucket_name" {
  description = "Name of the archive S3 bucket"
  value       = aws_s3_bucket.archive.id
}

output "archive_bucket_arn" {
  description = "ARN of the archive S3 bucket"
  value       = aws_s3_bucket.archive.arn
}

output "intelligent_bucket_name" {
  description = "Name of the Intelligent-Tiering S3 bucket"
  value       = aws_s3_bucket.intelligent.id
}

output "kms_key_id" {
  description = "KMS Key ID for S3 encryption"
  value       = aws_kms_key.s3_encryption.key_id
}

output "kms_key_arn" {
  description = "KMS Key ARN for S3 encryption"
  value       = aws_kms_key.s3_encryption.arn
}

output "s3_readonly_role_arn" {
  description = "ARN of S3 Read-Only IAM Role"
  value       = aws_iam_role.s3_readonly.arn
}

output "s3_readwrite_role_arn" {
  description = "ARN of S3 Read-Write IAM Role"
  value       = aws_iam_role.s3_readwrite.arn
}

output "test_commands" {
  description = "Commands to test the S3 bucket"
  value = <<-EOT
    # Upload a test file
    echo "Test content" > test.txt
    aws s3 cp test.txt s3://${aws_s3_bucket.main.id}/test.txt

    # List objects
    aws s3 ls s3://${aws_s3_bucket.main.id}/

    # Check versioning
    aws s3api list-object-versions --bucket ${aws_s3_bucket.main.id}

    # Check lifecycle rules
    aws s3api get-bucket-lifecycle-configuration --bucket ${aws_s3_bucket.main.id}

    # Check encryption
    aws s3api get-bucket-encryption --bucket ${aws_s3_bucket.main.id}
  EOT
}
