#!/bin/bash
# Lab 13 Cleanup Script

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

STACK_NAME="${STACK_NAME:-lab13-rds-multiaz}"
REGION="${AWS_REGION:-us-east-1}"

echo -e "${YELLOW}======================================${NC}"
echo -e "${YELLOW}Lab 13: Cleanup${NC}"
echo -e "${YELLOW}======================================${NC}"
echo ""
echo -e "${YELLOW}This will delete all RDS instances and snapshots${NC}"
read -p "Continue? (y/n) " -n 1 -r
echo
[[ ! $REPLY =~ ^[Yy]$ ]] && exit 0

echo -e "${YELLOW}Deleting CloudFormation stack...${NC}"
aws cloudformation delete-stack --stack-name $STACK_NAME --region $REGION

aws cloudformation wait stack-delete-complete --stack-name $STACK_NAME --region $REGION

echo -e "${GREEN}Cleanup Complete!${NC}"
