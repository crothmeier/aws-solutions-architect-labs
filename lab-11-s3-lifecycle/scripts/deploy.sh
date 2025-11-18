#!/bin/bash

# Lab 11 Deployment Script
# Deploys S3 Bucket Policies, Versioning, and Lifecycle Management using CloudFormation

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
STACK_NAME="${STACK_NAME:-lab11-s3-lifecycle}"
REGION="${AWS_REGION:-us-east-1}"
TEMPLATE_FILE="cloudformation/template.yaml"

echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}Lab 11: S3 Lifecycle Deployment${NC}"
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
            --parameters ParameterKey=EnvironmentName,ParameterValue=Lab11 \
            --capabilities CAPABILITY_NAMED_IAM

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
        --parameters ParameterKey=EnvironmentName,ParameterValue=Lab11 \
        --capabilities CAPABILITY_NAMED_IAM

    echo -e "${YELLOW}Waiting for stack creation to complete...${NC}"
    echo -e "${YELLOW}This may take 2-3 minutes...${NC}"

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

# Get bucket name for testing
BUCKET_NAME=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs[?OutputKey==`MainBucketName`].OutputValue' \
    --output text)

echo ""
echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}Quick Test Commands:${NC}"
echo -e "${GREEN}======================================${NC}"
echo -e "Main Bucket: ${YELLOW}$BUCKET_NAME${NC}"
echo ""
echo -e "Upload a test file:"
echo -e "${YELLOW}echo 'Test content' > test.txt${NC}"
echo -e "${YELLOW}aws s3 cp test.txt s3://$BUCKET_NAME/test.txt${NC}"
echo ""
echo -e "List object versions:"
echo -e "${YELLOW}aws s3api list-object-versions --bucket $BUCKET_NAME${NC}"
echo ""
echo -e "Check lifecycle configuration:"
echo -e "${YELLOW}aws s3api get-bucket-lifecycle-configuration --bucket $BUCKET_NAME${NC}"
echo ""

# Run tests
echo -e "${YELLOW}Running validation tests...${NC}"
./scripts/test.sh

echo ""
echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}Deployment Complete!${NC}"
echo -e "${GREEN}======================================${NC}"
echo -e "${YELLOW}Remember to run ./scripts/cleanup.sh when done to avoid charges${NC}"
