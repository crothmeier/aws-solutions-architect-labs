#!/bin/bash
# Lab 12 Deployment Script - S3 Cross-Region Replication

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

STACK_NAME="${STACK_NAME:-lab12-s3-replication}"
REGION="${AWS_REGION:-us-east-1}"
DEST_REGION="${DEST_REGION:-us-west-2}"
TEMPLATE_FILE="cloudformation/template.yaml"

echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}Lab 12: S3 Replication Deployment${NC}"
echo -e "${GREEN}======================================${NC}"
echo ""

if ! command -v aws &> /dev/null; then
    echo -e "${RED}Error: AWS CLI is not installed${NC}"
    exit 1
fi

if [ ! -f "$TEMPLATE_FILE" ]; then
    echo -e "${RED}Error: Template file not found: $TEMPLATE_FILE${NC}"
    exit 1
fi

echo -e "${YELLOW}Validating CloudFormation template...${NC}"
aws cloudformation validate-template \
    --template-body file://$TEMPLATE_FILE \
    --region $REGION > /dev/null

echo -e "${GREEN}✓ Template validation successful${NC}"

# Create destination bucket first
DEST_BUCKET="lab12-destination-$(aws sts get-caller-identity --query Account --output text)"
echo -e "${YELLOW}Creating destination bucket in $DEST_REGION...${NC}"

aws s3api create-bucket \
    --bucket $DEST_BUCKET \
    --region $DEST_REGION \
    --create-bucket-configuration LocationConstraint=$DEST_REGION 2>/dev/null || \
echo -e "${YELLOW}Bucket may already exist${NC}"

# Enable versioning on destination
aws s3api put-bucket-versioning \
    --bucket $DEST_BUCKET \
    --versioning-configuration Status=Enabled \
    --region $DEST_REGION

# Create KMS key in destination region
KMS_KEY_ID=$(aws kms create-key \
    --description "Lab12 destination bucket encryption key" \
    --region $DEST_REGION \
    --query 'KeyMetadata.KeyId' \
    --output text 2>/dev/null || echo "")

if [ -n "$KMS_KEY_ID" ]; then
    aws kms create-alias \
        --alias-name alias/lab12-dest-key \
        --target-key-id $KMS_KEY_ID \
        --region $DEST_REGION 2>/dev/null || true
fi

echo -e "${GREEN}✓ Destination bucket prepared${NC}"

# Deploy CloudFormation stack
STACK_STATUS=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].StackStatus' \
    --output text 2>/dev/null || echo "DOES_NOT_EXIST")

if [ "$STACK_STATUS" != "DOES_NOT_EXIST" ]; then
    echo -e "${YELLOW}Updating stack...${NC}"
    aws cloudformation update-stack \
        --stack-name $STACK_NAME \
        --template-body file://$TEMPLATE_FILE \
        --region $REGION \
        --parameters ParameterKey=EnvironmentName,ParameterValue=Lab12 \
                     ParameterKey=DestinationRegion,ParameterValue=$DEST_REGION \
        --capabilities CAPABILITY_NAMED_IAM

    aws cloudformation wait stack-update-complete \
        --stack-name $STACK_NAME \
        --region $REGION
else
    echo -e "${YELLOW}Creating stack...${NC}"
    aws cloudformation create-stack \
        --stack-name $STACK_NAME \
        --template-body file://$TEMPLATE_FILE \
        --region $REGION \
        --parameters ParameterKey=EnvironmentName,ParameterValue=Lab12 \
                     ParameterKey=DestinationRegion,ParameterValue=$DEST_REGION \
        --capabilities CAPABILITY_NAMED_IAM

    aws cloudformation wait stack-create-complete \
        --stack-name $STACK_NAME \
        --region $REGION
fi

echo -e "${GREEN}✓ Stack deployed successfully${NC}"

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

./scripts/test.sh

echo -e "${GREEN}Deployment Complete!${NC}"
echo -e "${YELLOW}Remember to run ./scripts/cleanup.sh when done${NC}"
