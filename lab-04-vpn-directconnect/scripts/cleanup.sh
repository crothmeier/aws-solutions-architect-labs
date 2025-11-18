#!/bin/bash
set -e
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; NC='\033[0m'
STACK_NAME="${STACK_NAME:-lab04-vpn}"
REGION="${AWS_REGION:-us-east-1}"
echo -e "${YELLOW}Deleting Lab 04...${NC}"
aws cloudformation delete-stack --stack-name $STACK_NAME --region $REGION
aws cloudformation wait stack-delete-complete --stack-name $STACK_NAME --region $REGION 2>/dev/null || true
echo -e "${GREEN}✓ Cleanup complete${NC}"
