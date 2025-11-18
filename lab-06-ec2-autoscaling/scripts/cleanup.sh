#!/bin/bash

# Lab 06 Cleanup Script
# Deletes all resources created by the Auto Scaling lab

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
STACK_NAME="${STACK_NAME:-lab06-ec2-autoscaling}"
REGION="${AWS_REGION:-us-east-1}"

echo -e "${YELLOW}======================================${NC}"
echo -e "${YELLOW}Lab 06: Auto Scaling Cleanup${NC}"
echo -e "${YELLOW}======================================${NC}"
echo ""

# Check if stack exists
STACK_STATUS=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].StackStatus' \
    --output text 2>/dev/null || echo "NONE")

if [ "$STACK_STATUS" == "NONE" ]; then
    echo -e "${YELLOW}Stack $STACK_NAME does not exist. Nothing to clean up.${NC}"
    exit 0
fi

echo -e "${BLUE}Found stack: $STACK_NAME${NC}"
echo -e "${BLUE}Status: $STACK_STATUS${NC}"
echo ""

# Warning
echo -e "${RED}WARNING: This will delete all resources created by Lab 06${NC}"
echo -e "${YELLOW}This includes:${NC}"
echo "  - Auto Scaling Group and all EC2 instances"
echo "  - Launch Template"
echo "  - CloudWatch Alarms"
echo "  - Security Groups"
echo "  - VPC and associated networking resources"
echo ""

read -p "Are you sure you want to continue? (yes/no) " -r
echo

if [[ ! $REPLY =~ ^[Yy][Ee][Ss]$ ]]; then
    echo -e "${GREEN}Cleanup cancelled${NC}"
    exit 0
fi

# Get ASG name before deletion
ASG_NAME=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs[?OutputKey==`AutoScalingGroupName`].OutputValue' \
    --output text 2>/dev/null || echo "")

if [ ! -z "$ASG_NAME" ]; then
    echo -e "${YELLOW}Setting Auto Scaling Group desired capacity to 0...${NC}"
    aws autoscaling update-auto-scaling-group \
        --auto-scaling-group-name $ASG_NAME \
        --min-size 0 \
        --max-size 0 \
        --desired-capacity 0 \
        --region $REGION 2>/dev/null || true

    echo -e "${YELLOW}Waiting for instances to terminate...${NC}"
    sleep 30
fi

# Delete CloudFormation stack
echo -e "${BLUE}Deleting CloudFormation stack...${NC}"
aws cloudformation delete-stack \
    --stack-name $STACK_NAME \
    --region $REGION

echo -e "${YELLOW}Waiting for stack deletion to complete (this may take several minutes)...${NC}"
aws cloudformation wait stack-delete-complete \
    --stack-name $STACK_NAME \
    --region $REGION

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ Stack deleted successfully${NC}"
else
    echo -e "${RED}✗ Stack deletion failed or timed out${NC}"
    echo -e "${YELLOW}Check CloudFormation console for details${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}Cleanup Complete!${NC}"
echo -e "${GREEN}======================================${NC}"
echo ""
echo -e "${BLUE}All Lab 06 resources have been deleted.${NC}"
