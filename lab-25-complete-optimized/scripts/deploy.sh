#!/bin/bash
set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

LAB_NAME=$(basename $(pwd))
STACK_NAME="${STACK_NAME:-$LAB_NAME}"
REGION="${AWS_REGION:-us-east-1}"
TEMPLATE_FILE="cloudformation/template.yaml"

echo -e "${GREEN}=====================================${NC}"
echo -e "${GREEN}Deploying $LAB_NAME${NC}"
echo -e "${GREEN}=====================================${NC}"

if [ ! -f "$TEMPLATE_FILE" ]; then
    echo -e "${RED}Template not found. Using Terraform instead...${NC}"
    cd terraform && terraform init && terraform apply -auto-approve
    exit $?
fi

aws cloudformation create-stack \
    --stack-name $STACK_NAME \
    --template-body file://$TEMPLATE_FILE \
    --capabilities CAPABILITY_IAM \
    --region $REGION

echo -e "${YELLOW}Waiting for stack creation...${NC}"
aws cloudformation wait stack-create-complete \
    --stack-name $STACK_NAME \
    --region $REGION

echo -e "${GREEN}Deployment complete!${NC}"
aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs' \
    --output table
