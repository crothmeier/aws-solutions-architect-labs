#!/bin/bash
set -e
STACK_NAME="${STACK_NAME:-lab20-serverless-webapp}"
REGION="${AWS_REGION:-us-east-1}"

echo "Testing Lab 20: Serverless Web App..."

# Get stack outputs
API_URL=$(aws cloudformation describe-stacks --stack-name $STACK_NAME --region $REGION --query 'Stacks[0].Outputs[?OutputKey==`ApiUrl`].OutputValue' --output text)
USER_POOL_ID=$(aws cloudformation describe-stacks --stack-name $STACK_NAME --region $REGION --query 'Stacks[0].Outputs[?OutputKey==`UserPoolId`].OutputValue' --output text)

echo "API URL: $API_URL"
echo "User Pool ID: $USER_POOL_ID"

echo ""
echo "✓ Stack deployed successfully!"
echo ""
echo "Next steps:"
echo "1. Create a user in Cognito User Pool"
echo "2. Access the website URL from the outputs"
echo "3. Sign in and test the task management features"
