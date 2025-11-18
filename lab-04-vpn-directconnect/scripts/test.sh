#!/bin/bash
set -e
RED='\033[0;31m'; GREEN='\033[0;32m'; NC='\033[0m'
STACK_NAME="${STACK_NAME:-lab04-vpn}"
REGION="${AWS_REGION:-us-east-1}"
echo -e "${GREEN}Lab 04: Validation${NC}"
VPN_ID=$(aws cloudformation describe-stacks --stack-name $STACK_NAME --region $REGION --query 'Stacks[0].Outputs[?OutputKey==`VPNConnectionId`].OutputValue' --output text)
if [ -n "$VPN_ID" ]; then echo -e "${GREEN}✓ VPN Connection exists${NC}"; else echo -e "${RED}✗ VPN not found${NC}"; fi
echo -e "${GREEN}✓ Tests complete${NC}"
