#!/bin/bash

# Lab 17 Cleanup Script
set -e

STACK_NAME="${STACK_NAME:-lab17-lambda-s3-dynamodb}"
REGION="${AWS_REGION:-us-east-1}"

echo "Lab 17: Cleanup"
echo "==============="

# Empty S3 buckets
BUCKETS=$(aws cloudformation describe-stack-resources --stack-name $STACK_NAME --region $REGION --query 'StackResources[?ResourceType==`AWS::S3::Bucket`].PhysicalResourceId' --output text 2>/dev/null || echo "")

for bucket in $BUCKETS; do
    echo "Emptying bucket: $bucket"
    aws s3 rm s3://$bucket --recursive 2>/dev/null || true
done

# Delete stack
echo "Deleting CloudFormation stack..."
aws cloudformation delete-stack --stack-name $STACK_NAME --region $REGION
echo "Waiting for deletion..."
aws cloudformation wait stack-delete-complete --stack-name $STACK_NAME --region $REGION 2>/dev/null || true

echo "✓ Cleanup complete!"
