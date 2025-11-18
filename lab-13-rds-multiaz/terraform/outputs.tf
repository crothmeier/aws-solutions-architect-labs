output "db_endpoint" {
  description = "Primary database endpoint"
  value       = aws_db_instance.primary.endpoint
}

output "db_port" {
  description = "Database port"
  value       = aws_db_instance.primary.port
}

output "read_replica_endpoints" {
  description = "Read replica endpoints"
  value       = aws_db_instance.replica[*].endpoint
}

output "connection_command" {
  description = "Database connection command"
  value       = "${var.engine} -h ${aws_db_instance.primary.address} -u admin -p"
}
