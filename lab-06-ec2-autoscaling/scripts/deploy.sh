#!/bin/bash

# Lab 06 Deployment Script
# Deploys EC2 Auto Scaling infrastructure using CloudFormation

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
STACK_NAME="${STACK_NAME:-lab06-ec2-autoscaling}"
REGION="${AWS_REGION:-us-east-1}"
TEMPLATE_FILE="cloudformation/template.yaml"

echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}Lab 06: EC2 Auto Scaling Deployment${NC}"
echo -e "${GREEN}======================================${NC}"
echo ""

# Check if AWS CLI is installed
if ! command -v aws &> /dev/null; then
    echo -e "${RED}Error: AWS CLI is not installed${NC}"
    exit 1
fi

# Check if jq is installed
if ! command -v jq &> /dev/null; then
    echo -e "${YELLOW}Warning: jq is not installed. Output formatting will be limited${NC}"
fi

# Check if template file exists
if [ ! -f "$TEMPLATE_FILE" ]; then
    echo -e "${RED}Error: Template file not found: $TEMPLATE_FILE${NC}"
    exit 1
fi

# Validate template
echo -e "${YELLOW}Validating CloudFormation template...${NC}"
aws cloudformation validate-template \
    --template-body file://$TEMPLATE_FILE \
    --region $REGION > /dev/null

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ Template validation successful${NC}"
else
    echo -e "${RED}✗ Template validation failed${NC}"
    exit 1
fi

# Check if stack already exists
STACK_STATUS=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].StackStatus' \
    --output text 2>/dev/null || echo "NONE")

if [ "$STACK_STATUS" != "NONE" ] && [ "$STACK_STATUS" != "DELETE_COMPLETE" ]; then
    echo -e "${YELLOW}Stack $STACK_NAME already exists with status: $STACK_STATUS${NC}"
    read -p "Do you want to update the stack? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo -e "${BLUE}Updating stack...${NC}"
        aws cloudformation update-stack \
            --stack-name $STACK_NAME \
            --template-body file://$TEMPLATE_FILE \
            --parameters ParameterKey=EnvironmentName,ParameterValue=Lab06 \
            --capabilities CAPABILITY_IAM CAPABILITY_NAMED_IAM \
            --region $REGION

        echo -e "${YELLOW}Waiting for stack update to complete...${NC}"
        aws cloudformation wait stack-update-complete \
            --stack-name $STACK_NAME \
            --region $REGION

        echo -e "${GREEN}✓ Stack updated successfully${NC}"
    else
        echo -e "${YELLOW}Deployment cancelled${NC}"
        exit 0
    fi
else
    # Create stack
    echo -e "${BLUE}Creating CloudFormation stack...${NC}"
    aws cloudformation create-stack \
        --stack-name $STACK_NAME \
        --template-body file://$TEMPLATE_FILE \
        --parameters ParameterKey=EnvironmentName,ParameterValue=Lab06 \
        --capabilities CAPABILITY_IAM CAPABILITY_NAMED_IAM \
        --region $REGION

    echo -e "${YELLOW}Waiting for stack creation to complete (this may take 5-10 minutes)...${NC}"
    aws cloudformation wait stack-create-complete \
        --stack-name $STACK_NAME \
        --region $REGION

    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ Stack created successfully${NC}"
    else
        echo -e "${RED}✗ Stack creation failed${NC}"
        echo -e "${YELLOW}Check CloudFormation console for details${NC}"
        exit 1
    fi
fi

# Get outputs
echo ""
echo -e "${BLUE}Stack Outputs:${NC}"
aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs[*].[OutputKey,OutputValue]' \
    --output table

# Get ASG name
ASG_NAME=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs[?OutputKey==`AutoScalingGroupName`].OutputValue' \
    --output text)

echo ""
echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}Deployment Complete!${NC}"
echo -e "${GREEN}======================================${NC}"
echo ""
echo -e "${BLUE}Auto Scaling Group:${NC} $ASG_NAME"
echo ""
echo -e "${YELLOW}Next steps:${NC}"
echo "1. Wait 2-3 minutes for instances to launch"
echo "2. Run ./scripts/test.sh to validate the deployment"
echo "3. Get instance IPs:"
echo "   aws ec2 describe-instances \\"
echo "     --filters \"Name=tag:aws:autoscaling:groupName,Values=$ASG_NAME\" \\"
echo "               \"Name=instance-state-name,Values=running\" \\"
echo "     --query 'Reservations[].Instances[].[PublicIpAddress,InstanceId]' \\"
echo "     --output table"
echo ""
echo "4. Access web servers in your browser using the public IPs"
echo "5. To test auto scaling, SSH into an instance and run:"
echo "   stress-ng --cpu 2 --timeout 300s"
echo ""
echo -e "${YELLOW}Cleanup:${NC}"
echo "Run ./scripts/cleanup.sh to delete all resources"
