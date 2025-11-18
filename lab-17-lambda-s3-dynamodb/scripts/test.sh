#!/bin/bash

# Lab 17 Test Script
set -e

STACK_NAME="${STACK_NAME:-lab17-lambda-s3-dynamodb}"
REGION="${AWS_REGION:-us-east-1}"

echo "Testing Lab 17: Lambda + S3 + DynamoDB"
echo "======================================"

# Get stack outputs
UPLOAD_BUCKET=$(aws cloudformation describe-stacks --stack-name $STACK_NAME --region $REGION --query 'Stacks[0].Outputs[?OutputKey==`UploadBucketName`].OutputValue' --output text)
TABLE_NAME=$(aws cloudformation describe-stacks --stack-name $STACK_NAME --region $REGION --query 'Stacks[0].Outputs[?OutputKey==`TableName`].OutputValue' --output text)

echo "Upload Bucket: $UPLOAD_BUCKET"
echo "DynamoDB Table: $TABLE_NAME"

# Test 1: Upload a file
echo ""
echo "Test 1: Uploading test file..."
echo '{"name":"test","data":[1,2,3]}' > /tmp/test-file.json
aws s3 cp /tmp/test-file.json s3://$UPLOAD_BUCKET/uploads/test-file.json
echo "✓ File uploaded"

# Wait for processing
echo "Waiting for Lambda processing..."
sleep 5

# Test 2: Check DynamoDB
echo ""
echo "Test 2: Checking DynamoDB..."
aws dynamodb scan --table-name $TABLE_NAME --max-items 5
echo "✓ DynamoDB check complete"

echo ""
echo "All tests completed successfully!"
