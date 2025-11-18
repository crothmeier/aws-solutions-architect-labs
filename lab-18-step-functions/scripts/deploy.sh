#!/bin/bash
set -e
STACK_NAME="${STACK_NAME:-lab18-step-functions}"
REGION="${AWS_REGION:-us-east-1}"
echo "Deploying Lab 18: Step Functions..."
aws cloudformation create-stack --stack-name $STACK_NAME --template-body file://cloudformation/template.yaml --capabilities CAPABILITY_IAM --region $REGION
aws cloudformation wait stack-create-complete --stack-name $STACK_NAME --region $REGION
echo "Deployment complete!"
aws cloudformation describe-stacks --stack-name $STACK_NAME --region $REGION --query 'Stacks[0].Outputs[*].[OutputKey,OutputValue]' --output table
