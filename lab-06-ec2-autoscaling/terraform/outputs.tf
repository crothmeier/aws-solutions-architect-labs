output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.main.id
}

output "public_subnet_1_id" {
  description = "Public Subnet 1 ID"
  value       = aws_subnet.public_1.id
}

output "public_subnet_2_id" {
  description = "Public Subnet 2 ID"
  value       = aws_subnet.public_2.id
}

output "autoscaling_group_name" {
  description = "Auto Scaling Group Name"
  value       = aws_autoscaling_group.web_server.name
}

output "autoscaling_group_arn" {
  description = "Auto Scaling Group ARN"
  value       = aws_autoscaling_group.web_server.arn
}

output "launch_template_id" {
  description = "Launch Template ID"
  value       = aws_launch_template.web_server.id
}

output "launch_template_latest_version" {
  description = "Launch Template Latest Version"
  value       = aws_launch_template.web_server.latest_version
}

output "web_server_security_group_id" {
  description = "Security Group ID for Web Servers"
  value       = aws_security_group.web_server.id
}

output "high_cpu_alarm_arn" {
  description = "CloudWatch High CPU Alarm ARN"
  value       = aws_cloudwatch_metric_alarm.high_cpu.arn
}

output "low_cpu_alarm_arn" {
  description = "CloudWatch Low CPU Alarm ARN"
  value       = aws_cloudwatch_metric_alarm.low_cpu.arn
}

output "test_commands" {
  description = "Commands to test the deployment"
  value = <<-EOT
    # Get instance IPs
    aws ec2 describe-instances \
      --filters "Name=tag:aws:autoscaling:groupName,Values=${aws_autoscaling_group.web_server.name}" \
                "Name=instance-state-name,Values=running" \
      --query 'Reservations[].Instances[].[PublicIpAddress,InstanceId,InstanceType,Placement.AvailabilityZone]' \
      --output table

    # Monitor Auto Scaling activities
    aws autoscaling describe-scaling-activities \
      --auto-scaling-group-name ${aws_autoscaling_group.web_server.name} \
      --max-records 10

    # To generate load (run on instance):
    # stress-ng --cpu 2 --timeout 300s --metrics-brief
  EOT
}

output "access_instructions" {
  description = "Instructions for accessing the web servers"
  value = <<-EOT
    1. Get instance public IPs:
       aws ec2 describe-instances \
         --filters "Name=tag:aws:autoscaling:groupName,Values=${aws_autoscaling_group.web_server.name}" \
                   "Name=instance-state-name,Values=running" \
         --query 'Reservations[].Instances[].PublicIpAddress' \
         --output text

    2. Access web server in browser:
       http://<INSTANCE_PUBLIC_IP>

    3. SSH into instance (if key specified):
       ssh -i your-key.pem ec2-user@<INSTANCE_PUBLIC_IP>

    4. Generate load to test auto scaling:
       stress-ng --cpu 2 --timeout 300s
  EOT
}
