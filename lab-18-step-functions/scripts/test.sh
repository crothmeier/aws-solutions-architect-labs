#!/bin/bash
set -e
STACK_NAME="${STACK_NAME:-lab18-step-functions}"
REGION="${AWS_REGION:-us-east-1}"
echo "Testing Lab 18: Step Functions..."
STATE_MACHINE_ARN=$(aws cloudformation describe-stacks --stack-name $STACK_NAME --region $REGION --query 'Stacks[0].Outputs[?OutputKey==`StateMachineArn`].OutputValue' --output text)
echo "Starting execution..."
EXECUTION_ARN=$(aws stepfunctions start-execution --state-machine-arn $STATE_MACHINE_ARN --input '{"orderId":"TEST-001","items":[{"id":"A"}],"total":500}' --query 'executionArn' --output text)
echo "Execution started: $EXECUTION_ARN"
sleep 10
aws stepfunctions describe-execution --execution-arn $EXECUTION_ARN
echo "Test complete!"
