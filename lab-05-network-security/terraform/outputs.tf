output "vpc_id" {
  value = aws_vpc.vpc.id
}

output "web_server_ip" {
  value = aws_instance.web_server.public_ip
}

output "web_server_sg_id" {
  value = aws_security_group.web_server_sg.id
}
