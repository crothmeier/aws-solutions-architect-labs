#!/bin/bash

# Lab 03 Cleanup Script

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

STACK_NAME="${STACK_NAME:-lab03-vpc-peering-tgw}"
REGION="${AWS_REGION:-us-east-1}"

echo -e "${GREEN}======================================"
echo "Lab 03: Cleanup"
echo -e "======================================${NC}"

STACK_STATUS=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME --region $REGION \
    --query 'Stacks[0].StackStatus' --output text 2>/dev/null || echo "DOES_NOT_EXIST")

if [ "$STACK_STATUS" = "DOES_NOT_EXIST" ]; then
    echo -e "${YELLOW}Stack not found${NC}"
    exit 0
fi

echo -e "${RED}WARNING: Deleting all resources${NC}"
read -p "Continue? (yes/no) " -r
if [[ ! $REPLY =~ ^[Yy][Ee][Ss]$ ]]; then
    exit 0
fi

echo -e "${YELLOW}Deleting stack...${NC}"
aws cloudformation delete-stack --stack-name $STACK_NAME --region $REGION

echo -e "${YELLOW}Waiting for deletion (5-10 minutes)...${NC}"
aws cloudformation wait stack-delete-complete \
    --stack-name $STACK_NAME --region $REGION 2>/dev/null || true

echo -e "${GREEN}✓ Cleanup complete${NC}"
