output "vpc_a_id" {
  description = "VPC A ID"
  value       = aws_vpc.vpc_a.id
}

output "vpc_b_id" {
  description = "VPC B ID"
  value       = aws_vpc.vpc_b.id
}

output "vpc_c_id" {
  description = "VPC C ID"
  value       = aws_vpc.vpc_c.id
}

output "instance_a_public_ip" {
  description = "Instance A Public IP"
  value       = aws_instance.instance_a.public_ip
}

output "instance_b_public_ip" {
  description = "Instance B Public IP"
  value       = aws_instance.instance_b.public_ip
}

output "instance_c_public_ip" {
  description = "Instance C Public IP"
  value       = aws_instance.instance_c.public_ip
}

output "instance_a_private_ip" {
  description = "Instance A Private IP"
  value       = aws_instance.instance_a.private_ip
}

output "instance_b_private_ip" {
  description = "Instance B Private IP"
  value       = aws_instance.instance_b.private_ip
}

output "instance_c_private_ip" {
  description = "Instance C Private IP"
  value       = aws_instance.instance_c.private_ip
}

output "peering_connection_ab" {
  description = "VPC Peering Connection A-B"
  value       = var.deployment_type != "TransitGateway" ? aws_vpc_peering_connection.peering_ab[0].id : null
}

output "peering_connection_ac" {
  description = "VPC Peering Connection A-C"
  value       = var.deployment_type != "TransitGateway" ? aws_vpc_peering_connection.peering_ac[0].id : null
}

output "peering_connection_bc" {
  description = "VPC Peering Connection B-C"
  value       = var.deployment_type != "TransitGateway" ? aws_vpc_peering_connection.peering_bc[0].id : null
}

output "transit_gateway_id" {
  description = "Transit Gateway ID"
  value       = var.deployment_type != "VPCPeering" ? aws_ec2_transit_gateway.tgw[0].id : null
}

output "ssh_commands" {
  description = "SSH commands to access instances"
  value = {
    instance_a = "ssh ec2-user@${aws_instance.instance_a.public_ip}"
    instance_b = "ssh ec2-user@${aws_instance.instance_b.public_ip}"
    instance_c = "ssh ec2-user@${aws_instance.instance_c.public_ip}"
  }
}

output "test_connectivity" {
  description = "Test connectivity between VPCs"
  value = {
    from_a_to_b = "ping ${aws_instance.instance_b.private_ip}"
    from_a_to_c = "ping ${aws_instance.instance_c.private_ip}"
    from_b_to_a = "ping ${aws_instance.instance_a.private_ip}"
    from_b_to_c = "ping ${aws_instance.instance_c.private_ip}"
  }
}
