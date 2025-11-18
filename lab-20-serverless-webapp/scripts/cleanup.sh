#!/bin/bash
set -e
STACK_NAME="${STACK_NAME:-lab20-serverless-webapp}"
REGION="${AWS_REGION:-us-east-1}"

echo "Cleaning up Lab 20..."

# Empty S3 bucket
BUCKET=$(aws cloudformation describe-stack-resources --stack-name $STACK_NAME --region $REGION --query 'StackResources[?ResourceType==`AWS::S3::Bucket`].PhysicalResourceId' --output text 2>/dev/null || echo "")
if [ ! -z "$BUCKET" ]; then
    echo "Emptying S3 bucket: $BUCKET"
    aws s3 rm s3://$BUCKET --recursive 2>/dev/null || true
fi

# Delete stack
aws cloudformation delete-stack --stack-name $STACK_NAME --region $REGION
echo "Waiting for deletion..."
aws cloudformation wait stack-delete-complete --stack-name $STACK_NAME --region $REGION 2>/dev/null || true

echo "✓ Cleanup complete!"
