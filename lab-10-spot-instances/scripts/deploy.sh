#!/bin/bash
# Lab 10: Spot Instances Deployment
set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

STACK_NAME="${STACK_NAME:-lab10-spot-instances}"
REGION="${AWS_REGION:-us-east-1}"

echo -e "${GREEN}Lab 10: Spot Instances Deployment${NC}\n"

aws cloudformation create-stack \
  --stack-name $STACK_NAME \
  --template-body file://cloudformation/template.yaml \
  --capabilities CAPABILITY_IAM \
  --region $REGION

echo -e "${YELLOW}Waiting for stack creation...${NC}"
aws cloudformation wait stack-create-complete --stack-name $STACK_NAME --region $REGION

echo -e "${GREEN}✓ Deployment complete${NC}"

ALB_DNS=$(aws cloudformation describe-stacks --stack-name $STACK_NAME --region $REGION \
  --query 'Stacks[0].Outputs[?OutputKey==`LoadBalancerDNS`].OutputValue' --output text)

echo ""
echo -e "${GREEN}Application URL: http://$ALB_DNS${NC}"
echo "Wait 2-3 minutes for instances to become healthy"
echo "Run ./scripts/test.sh to validate"
