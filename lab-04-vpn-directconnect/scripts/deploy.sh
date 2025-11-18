#!/bin/bash
set -e
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; NC='\033[0m'
STACK_NAME="${STACK_NAME:-lab04-vpn}"
REGION="${AWS_REGION:-us-east-1}"
echo -e "${GREEN}Lab 04: VPN Deployment${NC}"
aws cloudformation create-stack --stack-name $STACK_NAME --template-body file://cloudformation/template.yaml --region $REGION --capabilities CAPABILITY_IAM
aws cloudformation wait stack-create-complete --stack-name $STACK_NAME --region $REGION
echo -e "${GREEN}✓ Deployment complete${NC}"
aws cloudformation describe-stacks --stack-name $STACK_NAME --region $REGION --query 'Stacks[0].Outputs[*].[OutputKey,OutputValue]' --output table
