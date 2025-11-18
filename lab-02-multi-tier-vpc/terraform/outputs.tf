output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.main.id
}

output "vpc_cidr" {
  description = "VPC CIDR Block"
  value       = aws_vpc.main.cidr_block
}

output "public_subnet_1_id" {
  description = "Public Subnet 1 ID"
  value       = aws_subnet.public_1.id
}

output "public_subnet_2_id" {
  description = "Public Subnet 2 ID"
  value       = aws_subnet.public_2.id
}

output "private_subnet_1_id" {
  description = "Private Subnet 1 ID"
  value       = aws_subnet.private_1.id
}

output "private_subnet_2_id" {
  description = "Private Subnet 2 ID"
  value       = aws_subnet.private_2.id
}

output "nat_gateway_1_id" {
  description = "NAT Gateway 1 ID (AZ1)"
  value       = aws_nat_gateway.nat_1.id
}

output "nat_gateway_2_id" {
  description = "NAT Gateway 2 ID (AZ2)"
  value       = aws_nat_gateway.nat_2.id
}

output "nat_gateway_1_eip" {
  description = "NAT Gateway 1 Elastic IP"
  value       = aws_eip.nat_gateway_1.public_ip
}

output "nat_gateway_2_eip" {
  description = "NAT Gateway 2 Elastic IP"
  value       = aws_eip.nat_gateway_2.public_ip
}

output "bastion_host_public_ip" {
  description = "Bastion Host Public IP"
  value       = aws_instance.bastion.public_ip
}

output "bastion_host_private_ip" {
  description = "Bastion Host Private IP"
  value       = aws_instance.bastion.private_ip
}

output "private_instance_1_ip" {
  description = "Private Instance 1 IP"
  value       = aws_instance.private_1.private_ip
}

output "private_instance_2_ip" {
  description = "Private Instance 2 IP"
  value       = aws_instance.private_2.private_ip
}

output "bastion_ssh_command" {
  description = "SSH command to access bastion host"
  value       = "ssh -i your-key.pem ec2-user@${aws_instance.bastion.public_ip}"
}

output "cost_warning" {
  description = "Cost Warning"
  value       = "WARNING: NAT Gateways cost ~$65/month for 2 gateways. Run 'terraform destroy' when done!"
}
