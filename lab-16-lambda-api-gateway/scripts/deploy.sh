#!/bin/bash

# Lab 16 Deployment Script
# Deploys Lambda Functions with API Gateway using CloudFormation

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
STACK_NAME="${STACK_NAME:-lab16-lambda-api-gateway}"
REGION="${AWS_REGION:-us-east-1}"
TEMPLATE_FILE="cloudformation/template.yaml"

echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}Lab 16: Lambda + API Gateway Deployment${NC}"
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

if [ "$STACK_STATUS" != "NONE" ]; then
    echo -e "${YELLOW}Stack $STACK_NAME already exists with status: $STACK_STATUS${NC}"
    echo -e "${YELLOW}Updating stack...${NC}"

    aws cloudformation update-stack \
        --stack-name $STACK_NAME \
        --template-body file://$TEMPLATE_FILE \
        --parameters ParameterKey=EnvironmentName,ParameterValue=Lab16 \
        --capabilities CAPABILITY_IAM CAPABILITY_NAMED_IAM \
        --region $REGION 2>&1 | grep -v "No updates are to be performed" || true

    echo -e "${BLUE}Waiting for stack update to complete...${NC}"
    aws cloudformation wait stack-update-complete \
        --stack-name $STACK_NAME \
        --region $REGION 2>/dev/null || true
else
    echo -e "${YELLOW}Creating new stack...${NC}"

    aws cloudformation create-stack \
        --stack-name $STACK_NAME \
        --template-body file://$TEMPLATE_FILE \
        --parameters ParameterKey=EnvironmentName,ParameterValue=Lab16 \
        --capabilities CAPABILITY_IAM CAPABILITY_NAMED_IAM \
        --region $REGION \
        --tags Key=Lab,Value=Lab16 Key=ManagedBy,Value=CloudFormation

    echo -e "${BLUE}Waiting for stack creation to complete (this may take 5-10 minutes)...${NC}"
    aws cloudformation wait stack-create-complete \
        --stack-name $STACK_NAME \
        --region $REGION
fi

# Get stack outputs
echo ""
echo -e "${GREEN}✓ Deployment completed successfully!${NC}"
echo ""
echo -e "${BLUE}Stack Outputs:${NC}"
echo -e "${BLUE}=============${NC}"

aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs[*].[OutputKey,OutputValue]' \
    --output table

# Get API URL and Key
API_URL=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs[?OutputKey==`ApiUrl`].OutputValue' \
    --output text)

API_KEY_ID=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs[?OutputKey==`ApiKeyId`].OutputValue' \
    --output text)

# Get API Key value
if [ ! -z "$API_KEY_ID" ]; then
    API_KEY=$(aws apigateway get-api-key \
        --api-key $API_KEY_ID \
        --include-value \
        --region $REGION \
        --query 'value' \
        --output text 2>/dev/null || echo "")
fi

echo ""
echo -e "${BLUE}Quick Test Commands:${NC}"
echo -e "${BLUE}===================${NC}"
if [ ! -z "$API_URL" ]; then
    echo -e "Test GET /users (no auth):"
    echo -e "  ${YELLOW}curl -X GET $API_URL/users${NC}"
    echo ""

    if [ ! -z "$API_KEY" ]; then
        echo -e "Test POST /users (with API key):"
        echo -e "  ${YELLOW}curl -X POST $API_URL/users \\${NC}"
        echo -e "    ${YELLOW}-H \"x-api-key: $API_KEY\" \\${NC}"
        echo -e "    ${YELLOW}-H \"Content-Type: application/json\" \\${NC}"
        echo -e "    ${YELLOW}-d '{\"name\":\"John Doe\",\"email\":\"john@example.com\"}'${NC}"
        echo ""

        echo -e "Test GET /products:"
        echo -e "  ${YELLOW}curl -X GET $API_URL/products${NC}"
        echo ""
    fi
fi

echo -e "${GREEN}To run validation tests, execute:${NC}"
echo -e "  ${YELLOW}./scripts/test.sh${NC}"
echo ""
echo -e "${GREEN}To clean up resources, execute:${NC}"
echo -e "  ${YELLOW}./scripts/cleanup.sh${NC}"
echo ""
