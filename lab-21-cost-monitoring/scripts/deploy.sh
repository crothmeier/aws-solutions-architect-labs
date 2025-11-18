#!/bin/bash

# Lab 21 Deployment Script
# Deploys Cost Monitoring infrastructure using CloudFormation

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
STACK_NAME="${STACK_NAME:-lab21-cost-monitoring}"
REGION="${AWS_REGION:-us-east-1}"
TEMPLATE_FILE="cloudformation/template.yaml"

echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}Lab 21: Cost Monitoring Deployment${NC}"
echo -e "${GREEN}======================================${NC}"
echo ""

# Check if AWS CLI is installed
if ! command -v aws &> /dev/null; then
    echo -e "${RED}Error: AWS CLI is not installed${NC}"
    exit 1
fi

# Check if template file exists
if [ ! -f "$TEMPLATE_FILE" ]; then
    echo -e "${RED}Error: Template file not found: $TEMPLATE_FILE${NC}"
    exit 1
fi

# Prompt for email address
read -p "Enter email address for alerts: " EMAIL_ADDRESS
if [ -z "$EMAIL_ADDRESS" ]; then
    echo -e "${RED}Error: Email address is required${NC}"
    exit 1
fi

# Prompt for budget limit
read -p "Enter monthly budget limit in USD [100]: " MONTHLY_BUDGET
MONTHLY_BUDGET=${MONTHLY_BUDGET:-100}

read -p "Enter EC2 budget limit in USD [50]: " EC2_BUDGET
EC2_BUDGET=${EC2_BUDGET:-50}

read -p "Enter project budget limit in USD [20]: " PROJECT_BUDGET
PROJECT_BUDGET=${PROJECT_BUDGET:-20}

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
    --output text 2>/dev/null || echo "DOES_NOT_EXIST")

if [ "$STACK_STATUS" != "DOES_NOT_EXIST" ]; then
    echo -e "${YELLOW}Stack $STACK_NAME already exists with status: $STACK_STATUS${NC}"
    read -p "Do you want to update the stack? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo -e "${YELLOW}Updating stack...${NC}"
        aws cloudformation update-stack \
            --stack-name $STACK_NAME \
            --template-body file://$TEMPLATE_FILE \
            --region $REGION \
            --capabilities CAPABILITY_IAM \
            --parameters \
                ParameterKey=EmailAddress,ParameterValue=$EMAIL_ADDRESS \
                ParameterKey=MonthlyBudgetLimit,ParameterValue=$MONTHLY_BUDGET \
                ParameterKey=EC2BudgetLimit,ParameterValue=$EC2_BUDGET \
                ParameterKey=ProjectBudgetLimit,ParameterValue=$PROJECT_BUDGET

        echo -e "${YELLOW}Waiting for stack update to complete...${NC}"
        aws cloudformation wait stack-update-complete \
            --stack-name $STACK_NAME \
            --region $REGION

        echo -e "${GREEN}✓ Stack updated successfully${NC}"
    else
        echo -e "${YELLOW}Update cancelled${NC}"
        exit 0
    fi
else
    # Create stack
    echo -e "${YELLOW}Creating stack: $STACK_NAME${NC}"
    aws cloudformation create-stack \
        --stack-name $STACK_NAME \
        --template-body file://$TEMPLATE_FILE \
        --region $REGION \
        --capabilities CAPABILITY_IAM \
        --parameters \
            ParameterKey=EmailAddress,ParameterValue=$EMAIL_ADDRESS \
            ParameterKey=MonthlyBudgetLimit,ParameterValue=$MONTHLY_BUDGET \
            ParameterKey=EC2BudgetLimit,ParameterValue=$EC2_BUDGET \
            ParameterKey=ProjectBudgetLimit,ParameterValue=$PROJECT_BUDGET

    echo -e "${YELLOW}Waiting for stack creation to complete...${NC}"
    echo -e "${YELLOW}This may take 3-5 minutes...${NC}"

    aws cloudformation wait stack-create-complete \
        --stack-name $STACK_NAME \
        --region $REGION

    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ Stack created successfully${NC}"
    else
        echo -e "${RED}✗ Stack creation failed${NC}"
        exit 1
    fi
fi

# Display outputs
echo ""
echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}Stack Outputs:${NC}"
echo -e "${GREEN}======================================${NC}"
aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs[*].[OutputKey,OutputValue]' \
    --output table

echo ""
echo -e "${BLUE}======================================${NC}"
echo -e "${BLUE}Post-Deployment Steps:${NC}"
echo -e "${BLUE}======================================${NC}"
echo -e "${YELLOW}1. Check your email and confirm SNS subscriptions (3 emails)${NC}"
echo -e "${YELLOW}2. Enable billing alerts in Account settings if not already enabled:${NC}"
echo -e "   https://console.aws.amazon.com/billing/home#/preferences"
echo -e "${YELLOW}3. Activate cost allocation tags in Billing console:${NC}"
echo -e "   - Go to: https://console.aws.amazon.com/billing/home#/tags"
echo -e "   - Activate tags: Environment, Project, Owner, CostCenter"
echo -e "${YELLOW}4. Enable Cost Explorer (if not already enabled):${NC}"
echo -e "   https://console.aws.amazon.com/cost-management/home#/cost-explorer"
echo -e "${YELLOW}5. Wait 24 hours for cost data to populate${NC}"
echo ""

# Test Lambda functions
echo -e "${YELLOW}Testing Lambda functions...${NC}"
DAILY_FUNCTION=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs[?OutputKey==`DailyCostReportFunctionArn`].OutputValue' \
    --output text | awk -F: '{print $NF}')

if [ ! -z "$DAILY_FUNCTION" ]; then
    echo -e "${YELLOW}Invoking daily cost report function...${NC}"
    aws lambda invoke \
        --function-name $DAILY_FUNCTION \
        --region $REGION \
        /tmp/daily-output.json > /dev/null
    echo -e "${GREEN}✓ Daily report function invoked successfully${NC}"
fi

echo ""
echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}Deployment Complete!${NC}"
echo -e "${GREEN}======================================${NC}"
echo -e "${YELLOW}Remember to run ./scripts/cleanup.sh when done to avoid charges${NC}"
echo ""
