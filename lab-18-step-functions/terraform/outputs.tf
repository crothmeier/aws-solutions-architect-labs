output "state_machine_arn" {
  value = aws_sfn_state_machine.order_processing.arn
}

output "test_command" {
  value = "aws stepfunctions start-execution --state-machine-arn ${aws_sfn_state_machine.order_processing.arn} --input '{\"orderId\":\"TEST\",\"total\":100}'"
}
