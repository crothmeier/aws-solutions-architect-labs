#!/bin/bash
# Lab 07 Cleanup Script
set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

STACK_NAME="${STACK_NAME:-lab07-alb-asg}"
REGION="${AWS_REGION:-us-east-1}"

echo -e "${YELLOW}======================================${NC}"
echo -e "${YELLOW}Lab 07: Cleanup${NC}"
echo -e "${YELLOW}======================================${NC}"
echo ""

STACK_STATUS=$(aws cloudformation describe-stacks --stack-name $STACK_NAME --region $REGION \
    --query 'Stacks[0].StackStatus' --output text 2>/dev/null || echo "NONE")

if [ "$STACK_STATUS" == "NONE" ]; then
    echo -e "${YELLOW}Stack doesn't exist${NC}"
    exit 0
fi

echo -e "${RED}WARNING: This will delete all Lab 07 resources${NC}"
read -p "Continue? (yes/no) " -r
echo

if [[ ! $REPLY =~ ^[Yy][Ee][Ss]$ ]]; then
    echo -e "${GREEN}Cancelled${NC}"
    exit 0
fi

echo -e "${YELLOW}Deleting stack...${NC}"
aws cloudformation delete-stack --stack-name $STACK_NAME --region $REGION

echo -e "${YELLOW}Waiting for deletion...${NC}"
aws cloudformation wait stack-delete-complete --stack-name $STACK_NAME --region $REGION

echo -e "${GREEN}✓ Cleanup complete${NC}"
