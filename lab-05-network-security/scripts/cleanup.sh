#!/bin/bash
set -e
GREEN='\033[0;32m'; NC='\033[0m'
STACK_NAME="${STACK_NAME:-lab05-network-security}"
echo -e "${GREEN}Cleaning up Lab 05${NC}"
aws cloudformation delete-stack --stack-name $STACK_NAME
aws cloudformation wait stack-delete-complete --stack-name $STACK_NAME 2>/dev/null || true
echo -e "${GREEN}✓ Cleanup complete${NC}"
