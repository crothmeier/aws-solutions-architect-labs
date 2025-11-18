#!/bin/bash
# Lab 14 Cleanup Script

set -e

STACK_NAME="${STACK_NAME:-lab14-dynamodb}"
REGION="${AWS_REGION:-us-east-1}"

echo "Deleting CloudFormation stack..."
aws cloudformation delete-stack --stack-name $STACK_NAME --region $REGION
aws cloudformation wait stack-delete-complete --stack-name $STACK_NAME --region $REGION

echo "Cleanup Complete!"
