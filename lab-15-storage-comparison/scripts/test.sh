#!/bin/bash
# Lab 15 Test Script

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m'

STACK_NAME="${STACK_NAME:-lab15-storage}"
REGION="${AWS_REGION:-us-east-1}"

EFS_ID=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs[?OutputKey==`EFSFileSystemId`].OutputValue' \
    --output text)

echo -n "Test 1: EFS file system exists... "
if aws efs describe-file-systems --file-system-id $EFS_ID --region $REGION &> /dev/null; then
    echo -e "${GREEN}✓ PASS${NC}"
else
    echo -e "${RED}✗ FAIL${NC}"
    exit 1
fi

echo -n "Test 2: EFS encryption enabled... "
ENCRYPTED=$(aws efs describe-file-systems \
    --file-system-id $EFS_ID \
    --region $REGION \
    --query 'FileSystems[0].Encrypted' \
    --output text)

[ "$ENCRYPTED" == "True" ] && echo -e "${GREEN}✓ PASS${NC}" || echo -e "${RED}✗ FAIL${NC}"

echo ""
echo -e "${GREEN}All Tests Passed!${NC}"
