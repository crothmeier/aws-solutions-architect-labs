#!/bin/bash
set -e
STACK_NAME="${STACK_NAME:-lab19-eventbridge}"
REGION="${AWS_REGION:-us-east-1}"
echo "Deploying Lab 19: EventBridge..."
aws cloudformation create-stack --stack-name $STACK_NAME --template-body file://cloudformation/template.yaml --capabilities CAPABILITY_IAM --region $REGION
aws cloudformation wait stack-create-complete --stack-name $STACK_NAME --region $REGION
echo "Deployment complete!"
