output "efs_file_system_id" {
  description = "EFS File System ID"
  value       = aws_efs_file_system.main.id
}

output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.main.id
}
