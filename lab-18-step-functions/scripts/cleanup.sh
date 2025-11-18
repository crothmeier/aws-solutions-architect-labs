#!/bin/bash
set -e
STACK_NAME="${STACK_NAME:-lab18-step-functions}"
REGION="${AWS_REGION:-us-east-1}"
echo "Cleaning up Lab 18..."
aws cloudformation delete-stack --stack-name $STACK_NAME --region $REGION
echo "Cleanup initiated. Waiting for completion..."
aws cloudformation wait stack-delete-complete --stack-name $STACK_NAME --region $REGION 2>/dev/null || true
echo "Cleanup complete!"
