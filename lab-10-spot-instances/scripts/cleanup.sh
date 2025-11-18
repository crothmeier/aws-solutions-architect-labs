#!/bin/bash
# Lab 10: Cleanup
set -e

YELLOW='\033[1;33m'
GREEN='\033[0;32m'
NC='\033[0m'

STACK_NAME="${STACK_NAME:-lab10-spot-instances}"
REGION="${AWS_REGION:-us-east-1}"

echo -e "${YELLOW}Lab 10: Cleanup${NC}\n"

read -p "Delete all resources? (yes/no) " -r
[[ ! $REPLY =~ ^[Yy][Ee][Ss]$ ]] && exit 0

# Get ASG name and scale to 0
ASG_NAME=$(aws cloudformation describe-stacks --stack-name $STACK_NAME --region $REGION \
  --query 'Stacks[0].Outputs[?OutputKey==`AutoScalingGroupName`].OutputValue' --output text 2>/dev/null || true)

if [ -n "$ASG_NAME" ]; then
    echo -e "${YELLOW}Scaling ASG to 0...${NC}"
    aws autoscaling update-auto-scaling-group \
      --auto-scaling-group-name $ASG_NAME \
      --min-size 0 --max-size 0 --desired-capacity 0 --region $REGION 2>/dev/null || true
    sleep 20
fi

aws cloudformation delete-stack --stack-name $STACK_NAME --region $REGION
echo -e "${YELLOW}Waiting for deletion...${NC}"
aws cloudformation wait stack-delete-complete --stack-name $STACK_NAME --region $REGION

echo -e "${GREEN}✓ Cleanup complete${NC}"
