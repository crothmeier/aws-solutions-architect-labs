output "aws_vpc_id" {
  value = aws_vpc.aws_vpc.id
}

output "onprem_vpc_id" {
  value = aws_vpc.onprem_vpc.id
}

output "vpn_gateway_id" {
  value = aws_vpn_gateway.vgw.id
}

output "customer_gateway_id" {
  value = aws_customer_gateway.cgw.id
}

output "vpn_connection_id" {
  value = aws_vpn_connection.vpn.id
}

output "aws_instance_ip" {
  value = aws_instance.aws_instance.public_ip
}

output "onprem_instance_ip" {
  value = aws_instance.onprem_instance.public_ip
}
