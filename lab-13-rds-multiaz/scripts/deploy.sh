#!/bin/bash
# Lab 13 Deployment Script - RDS Multi-AZ

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

STACK_NAME="${STACK_NAME:-lab13-rds-multiaz}"
REGION="${AWS_REGION:-us-east-1}"
TEMPLATE_FILE="cloudformation/template.yaml"

echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}Lab 13: RDS Multi-AZ Deployment${NC}"
echo -e "${GREEN}======================================${NC}"
echo ""

# Check for DB password
if [ -z "$DB_PASSWORD" ]; then
    echo -n "Enter database password (min 8 characters): "
    read -s DB_PASSWORD
    echo
fi

aws cloudformation create-stack \
    --stack-name $STACK_NAME \
    --template-body file://$TEMPLATE_FILE \
    --region $REGION \
    --parameters \
        ParameterKey=EnvironmentName,ParameterValue=Lab13 \
        ParameterKey=DBPassword,ParameterValue=$DB_PASSWORD \
    --capabilities CAPABILITY_IAM

echo -e "${YELLOW}Waiting for stack creation (15-20 minutes)...${NC}"
aws cloudformation wait stack-create-complete --stack-name $STACK_NAME --region $REGION

echo -e "${GREEN}✓ Stack created successfully${NC}"

aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs[*].[OutputKey,OutputValue]' \
    --output table

echo -e "${GREEN}Deployment Complete!${NC}"
