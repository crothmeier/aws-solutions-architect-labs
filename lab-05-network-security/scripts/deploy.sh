#!/bin/bash
set -e
GREEN='\033[0;32m'; NC='\033[0m'
STACK_NAME="${STACK_NAME:-lab05-network-security}"
REGION="${AWS_REGION:-us-east-1}"
echo -e "${GREEN}Lab 05: Deploying Network Security${NC}"
aws cloudformation create-stack --stack-name $STACK_NAME --template-body file://cloudformation/template.yaml --region $REGION
aws cloudformation wait stack-create-complete --stack-name $STACK_NAME --region $REGION
echo -e "${GREEN}✓ Deployment complete${NC}"
