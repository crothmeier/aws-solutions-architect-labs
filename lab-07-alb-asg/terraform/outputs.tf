output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.main.id
}

output "alb_dns_name" {
  description = "ALB DNS name"
  value       = aws_lb.main.dns_name
}

output "alb_arn" {
  description = "ALB ARN"
  value       = aws_lb.main.arn
}

output "target_group_arn" {
  description = "Target Group ARN"
  value       = aws_lb_target_group.main.arn
}

output "asg_name" {
  description = "Auto Scaling Group name"
  value       = aws_autoscaling_group.main.name
}

output "alb_url" {
  description = "Application URL"
  value       = "http://${aws_lb.main.dns_name}"
}

output "test_commands" {
  description = "Test commands"
  value = <<-EOT
    # Access application:
    curl http://${aws_lb.main.dns_name}

    # Test load distribution:
    for i in {1..10}; do curl -s http://${aws_lb.main.dns_name} | grep "Instance ID"; done

    # Check target health:
    aws elbv2 describe-target-health --target-group-arn ${aws_lb_target_group.main.arn}
  EOT
}
