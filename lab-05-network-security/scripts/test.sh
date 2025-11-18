#!/bin/bash
set -e
GREEN='\033[0;32m'; NC='\033[0m'
echo -e "${GREEN}Lab 05: Running tests${NC}"
STACK_NAME="${STACK_NAME:-lab05-network-security}"
VPC_ID=$(aws cloudformation describe-stacks --stack-name $STACK_NAME --query 'Stacks[0].Outputs[?OutputKey==`VPCId`].OutputValue' --output text)
if [ -n "$VPC_ID" ]; then echo -e "${GREEN}✓ VPC exists${NC}"; fi
echo -e "${GREEN}✓ Tests complete${NC}"
