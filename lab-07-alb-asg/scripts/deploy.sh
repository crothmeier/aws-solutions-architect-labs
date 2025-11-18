#!/bin/bash
# Lab 07 Deployment Script
set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

STACK_NAME="${STACK_NAME:-lab07-alb-asg}"
REGION="${AWS_REGION:-us-east-1}"
TEMPLATE_FILE="cloudformation/template.yaml"

echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}Lab 07: ALB with ASG Deployment${NC}"
echo -e "${GREEN}======================================${NC}"
echo ""

if ! command -v aws &> /dev/null; then
    echo -e "${RED}Error: AWS CLI not installed${NC}"
    exit 1
fi

if [ ! -f "$TEMPLATE_FILE" ]; then
    echo -e "${RED}Error: Template not found: $TEMPLATE_FILE${NC}"
    exit 1
fi

echo -e "${YELLOW}Validating template...${NC}"
aws cloudformation validate-template --template-body file://$TEMPLATE_FILE --region $REGION > /dev/null

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ Template valid${NC}"
else
    echo -e "${RED}✗ Template validation failed${NC}"
    exit 1
fi

STACK_STATUS=$(aws cloudformation describe-stacks --stack-name $STACK_NAME --region $REGION \
    --query 'Stacks[0].StackStatus' --output text 2>/dev/null || echo "NONE")

if [ "$STACK_STATUS" != "NONE" ] && [ "$STACK_STATUS" != "DELETE_COMPLETE" ]; then
    echo -e "${YELLOW}Stack exists: $STACK_STATUS${NC}"
    read -p "Update stack? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        aws cloudformation update-stack --stack-name $STACK_NAME --template-body file://$TEMPLATE_FILE \
            --parameters ParameterKey=EnvironmentName,ParameterValue=Lab07 \
            --capabilities CAPABILITY_IAM CAPABILITY_NAMED_IAM --region $REGION
        aws cloudformation wait stack-update-complete --stack-name $STACK_NAME --region $REGION
        echo -e "${GREEN}✓ Stack updated${NC}"
    else
        echo -e "${YELLOW}Cancelled${NC}"
        exit 0
    fi
else
    echo -e "${BLUE}Creating stack...${NC}"
    aws cloudformation create-stack --stack-name $STACK_NAME --template-body file://$TEMPLATE_FILE \
        --parameters ParameterKey=EnvironmentName,ParameterValue=Lab07 \
        --capabilities CAPABILITY_IAM CAPABILITY_NAMED_IAM --region $REGION

    echo -e "${YELLOW}Waiting for completion (7-12 minutes)...${NC}"
    aws cloudformation wait stack-create-complete --stack-name $STACK_NAME --region $REGION
    echo -e "${GREEN}✓ Stack created${NC}"
fi

echo ""
echo -e "${BLUE}Outputs:${NC}"
aws cloudformation describe-stacks --stack-name $STACK_NAME --region $REGION \
    --query 'Stacks[0].Outputs[*].[OutputKey,OutputValue]' --output table

ALB_DNS=$(aws cloudformation describe-stacks --stack-name $STACK_NAME --region $REGION \
    --query 'Stacks[0].Outputs[?OutputKey==`LoadBalancerDNS`].OutputValue' --output text)

echo ""
echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}Deployment Complete!${NC}"
echo -e "${GREEN}======================================${NC}"
echo ""
echo -e "${BLUE}Application URL:${NC} http://$ALB_DNS"
echo ""
echo -e "${YELLOW}Next steps:${NC}"
echo "1. Wait 3-5 minutes for instances to register as healthy"
echo "2. Run ./scripts/test.sh to validate"
echo "3. Access http://$ALB_DNS in your browser"
echo ""
