#!/bin/bash
# Lab 08 Deployment Script
set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

STACK_NAME="${STACK_NAME:-lab08-ecs-fargate}"
REGION="${AWS_REGION:-us-east-1}"

echo -e "${GREEN}Lab 08: ECS Fargate Deployment${NC}"

# Deploy infrastructure
aws cloudformation create-stack \
  --stack-name $STACK_NAME \
  --template-body file://cloudformation/template.yaml \
  --parameters ParameterKey=EnvironmentName,ParameterValue=Lab08 \
  --capabilities CAPABILITY_IAM CAPABILITY_NAMED_IAM \
  --region $REGION

echo -e "${YELLOW}Waiting for stack creation...${NC}"
aws cloudformation wait stack-create-complete --stack-name $STACK_NAME --region $REGION

echo -e "${GREEN}✓ Infrastructure deployed${NC}"

# Get ECR repository URI
ECR_URI=$(aws cloudformation describe-stacks --stack-name $STACK_NAME --region $REGION \
  --query 'Stacks[0].Outputs[?OutputKey==`ECRRepositoryURI`].OutputValue' --output text)

echo "ECR Repository: $ECR_URI"
echo ""
echo "Next steps:"
echo "1. Build and push your container image to $ECR_URI"
echo "2. Update the stack with the new image URI"
echo "3. Run ./scripts/test.sh to validate"
