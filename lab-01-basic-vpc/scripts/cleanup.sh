#!/bin/bash

# Lab 01 Cleanup Script
# Deletes all resources created by the Basic VPC lab

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

STACK_NAME="${STACK_NAME:-lab01-basic-vpc}"
REGION="${AWS_REGION:-us-east-1}"

echo -e "${YELLOW}======================================${NC}"
echo -e "${YELLOW}Lab 01: Cleanup${NC}"
echo -e "${YELLOW}======================================${NC}"
echo ""
echo -e "${RED}WARNING: This will delete all resources created by Lab 01${NC}"
echo -e "${RED}This action cannot be undone!${NC}"
echo ""

read -p "Are you sure you want to continue? (yes/no) " -r
echo

if [[ ! $REPLY =~ ^[Yy][Ee][Ss]$ ]]; then
    echo -e "${GREEN}Cleanup cancelled${NC}"
    exit 0
fi

# Check if stack exists
STACK_STATUS=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].StackStatus' \
    --output text 2>/dev/null || echo "DOES_NOT_EXIST")

if [ "$STACK_STATUS" == "DOES_NOT_EXIST" ]; then
    echo -e "${YELLOW}Stack $STACK_NAME does not exist. Nothing to clean up.${NC}"
    exit 0
fi

echo -e "${YELLOW}Deleting CloudFormation stack: $STACK_NAME${NC}"

aws cloudformation delete-stack \
    --stack-name $STACK_NAME \
    --region $REGION

echo -e "${YELLOW}Waiting for stack deletion to complete...${NC}"
echo -e "${YELLOW}This may take 3-5 minutes...${NC}"

aws cloudformation wait stack-delete-complete \
    --stack-name $STACK_NAME \
    --region $REGION

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ Stack deleted successfully${NC}"
    echo ""
    echo -e "${GREEN}======================================${NC}"
    echo -e "${GREEN}Cleanup Complete!${NC}"
    echo -e "${GREEN}======================================${NC}"
    echo -e "${GREEN}All Lab 01 resources have been removed${NC}"
else
    echo -e "${RED}✗ Stack deletion failed${NC}"
    echo -e "${YELLOW}Please check the AWS Console for more details${NC}"
    exit 1
fi
