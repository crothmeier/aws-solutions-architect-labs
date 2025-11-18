#!/bin/bash
set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

LAB_NAME=$(basename $(pwd))
STACK_NAME="${STACK_NAME:-$LAB_NAME}"
REGION="${AWS_REGION:-us-east-1}"

echo -e "${YELLOW}=====================================${NC}"
echo -e "${YELLOW}Cleaning up $LAB_NAME${NC}"
echo -e "${YELLOW}=====================================${NC}"

echo -e "${RED}WARNING: This will delete all resources!${NC}"
read -p "Are you sure? (yes/no) " -r
if [[ ! $REPLY =~ ^[Yy][Ee][Ss]$ ]]; then
    echo -e "${YELLOW}Cleanup cancelled${NC}"
    exit 0
fi

# Try CloudFormation first
STACK_EXISTS=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION 2>/dev/null || echo "NOT_FOUND")

if [ "$STACK_EXISTS" != "NOT_FOUND" ]; then
    echo -e "${YELLOW}Deleting CloudFormation stack...${NC}"
    aws cloudformation delete-stack \
        --stack-name $STACK_NAME \
        --region $REGION
    
    aws cloudformation wait stack-delete-complete \
        --stack-name $STACK_NAME \
        --region $REGION
    
    echo -e "${GREEN}✓ Stack deleted${NC}"
else
    # Try Terraform
    if [ -d "terraform" ]; then
        echo -e "${YELLOW}Using Terraform to destroy resources...${NC}"
        cd terraform && terraform destroy -auto-approve
    fi
fi

echo -e "${GREEN}Cleanup complete!${NC}"
