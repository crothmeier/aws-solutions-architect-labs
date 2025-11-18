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

output "internet_gateway_id" {
  description = "Internet Gateway ID"
  value       = aws_internet_gateway.main.id
}

output "public_instance_1_public_ip" {
  description = "Public IP of Instance in Public Subnet 1"
  value       = aws_instance.public_1.public_ip
}

output "private_instance_1_private_ip" {
  description = "Private IP of Instance in Private Subnet 1"
  value       = aws_instance.private_1.private_ip
}

output "public_security_group_id" {
  description = "Public Security Group ID"
  value       = aws_security_group.public.id
}

output "private_security_group_id" {
  description = "Private Security Group ID"
  value       = aws_security_group.private.id
}

output "availability_zones" {
  description = "Availability zones used"
  value = [
    data.aws_availability_zones.available.names[0],
    data.aws_availability_zones.available.names[1]
  ]
}
