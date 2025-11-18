output "source_bucket_name" {
  description = "Name of the source S3 bucket"
  value       = aws_s3_bucket.source.id
}

output "source_bucket_arn" {
  description = "ARN of the source S3 bucket"
  value       = aws_s3_bucket.source.arn
}

output "destination_bucket_name" {
  description = "Name of the destination S3 bucket"
  value       = aws_s3_bucket.destination.id
}

output "destination_bucket_arn" {
  description = "ARN of the destination S3 bucket"
  value       = aws_s3_bucket.destination.arn
}

output "transfer_acceleration_endpoint" {
  description = "S3 Transfer Acceleration endpoint"
  value       = "${aws_s3_bucket.source.id}.s3-accelerate.amazonaws.com"
}

output "replication_role_arn" {
  description = "ARN of the S3 replication role"
  value       = aws_iam_role.replication.arn
}

output "source_kms_key_id" {
  description = "KMS Key ID for source bucket"
  value       = aws_kms_key.source.key_id
}

output "destination_kms_key_id" {
  description = "KMS Key ID for destination bucket"
  value       = aws_kms_key.destination.key_id
}

output "test_replication_commands" {
  description = "Commands to test replication"
  value = <<-EOT
    # Upload a test file to source bucket
    echo "Test replication" > test.txt
    aws s3 cp test.txt s3://${aws_s3_bucket.source.id}/documents/test.txt --region ${var.source_region}

    # Wait 1-2 minutes, then check in destination
    aws s3 ls s3://${aws_s3_bucket.destination.id}/documents/ --region ${var.destination_region}

    # Check replication status
    aws s3api head-object \
      --bucket ${aws_s3_bucket.source.id} \
      --key documents/test.txt \
      --region ${var.source_region} \
      --query ReplicationStatus
  EOT
}
