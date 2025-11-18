#!/bin/bash
# Lab 15 Deployment Script

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

STACK_NAME="${STACK_NAME:-lab15-storage}"
REGION="${AWS_REGION:-us-east-1}"
TEMPLATE_FILE="cloudformation/template.yaml"

echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}Lab 15: Storage Comparison Deployment${NC}"
echo -e "${GREEN}======================================${NC}"
echo ""

if [ -z "$KEY_NAME" ]; then
    echo -n "Enter EC2 Key Pair name: "
    read KEY_NAME
fi

aws cloudformation create-stack \
    --stack-name $STACK_NAME \
    --template-body file://$TEMPLATE_FILE \
    --region $REGION \
    --parameters \
        ParameterKey=EnvironmentName,ParameterValue=Lab15 \
        ParameterKey=KeyName,ParameterValue=$KEY_NAME \
    --capabilities CAPABILITY_IAM

echo -e "${YELLOW}Waiting for stack creation (10-15 minutes)...${NC}"
aws cloudformation wait stack-create-complete --stack-name $STACK_NAME --region $REGION

echo -e "${GREEN}✓ Stack created successfully${NC}"

aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs[*].[OutputKey,OutputValue]' \
    --output table

echo -e "${GREEN}Deployment Complete!${NC}"
