#!/bin/bash

# Lab 02 Deployment Script
# Deploys Multi-Tier VPC with NAT Gateway and Bastion Host using CloudFormation

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
STACK_NAME="${STACK_NAME:-lab02-multi-tier-vpc}"
REGION="${AWS_REGION:-us-east-1}"
TEMPLATE_FILE="cloudformation/template.yaml"

echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}Lab 02: Multi-Tier VPC Deployment${NC}"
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

# Check for SSH key pair
echo -e "${YELLOW}Checking for SSH key pair...${NC}"
KEY_PAIRS=$(aws ec2 describe-key-pairs --region $REGION --query 'KeyPairs[*].KeyName' --output text 2>/dev/null || echo "")

if [ -z "$KEY_PAIRS" ]; then
    echo -e "${RED}Error: No SSH key pairs found in region $REGION${NC}"
    echo -e "${YELLOW}Please create a key pair first:${NC}"
    echo "  aws ec2 create-key-pair --key-name lab02-key --query 'KeyMaterial' --output text > lab02-key.pem"
    echo "  chmod 400 lab02-key.pem"
    exit 1
fi

echo -e "${GREEN}Available key pairs:${NC}"
echo "$KEY_PAIRS"
echo ""

# Prompt for key pair name
read -p "Enter the key pair name to use (or press Enter for first available): " KEY_PAIR_INPUT
if [ -z "$KEY_PAIR_INPUT" ]; then
    KEY_PAIR_NAME=$(echo "$KEY_PAIRS" | awk '{print $1}')
else
    KEY_PAIR_NAME="$KEY_PAIR_INPUT"
fi

echo -e "${GREEN}Using key pair: $KEY_PAIR_NAME${NC}"
echo ""

# Get user's public IP for bastion security group
echo -e "${YELLOW}Getting your public IP for bastion security group...${NC}"
USER_IP=$(curl -s https://checkip.amazonaws.com)
if [ -z "$USER_IP" ]; then
    echo -e "${YELLOW}Warning: Could not determine your public IP${NC}"
    BASTION_CIDR="0.0.0.0/0"
else
    BASTION_CIDR="${USER_IP}/32"
    echo -e "${GREEN}Your IP: $USER_IP${NC}"
fi

# Cost warning
echo ""
echo -e "${RED}======================================${NC}"
echo -e "${RED}COST WARNING${NC}"
echo -e "${RED}======================================${NC}"
echo -e "${YELLOW}This lab deploys 2 NAT Gateways which cost:${NC}"
echo -e "${YELLOW}- ~\$0.045/hour per NAT Gateway${NC}"
echo -e "${YELLOW}- ~\$65/month if left running 24/7${NC}"
echo -e "${YELLOW}${NC}"
echo -e "${YELLOW}IMPORTANT: Delete the stack immediately after completing the lab!${NC}"
echo -e "${RED}======================================${NC}"
echo ""

read -p "Do you want to proceed? (yes/no) " -r
if [[ ! $REPLY =~ ^[Yy][Ee][Ss]$ ]]; then
    echo -e "${YELLOW}Deployment cancelled${NC}"
    exit 0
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
            --parameters \
                ParameterKey=EnvironmentName,ParameterValue=Lab02 \
                ParameterKey=KeyPairName,ParameterValue=$KEY_PAIR_NAME \
                ParameterKey=BastionSSHLocation,ParameterValue=$BASTION_CIDR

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
        --parameters \
            ParameterKey=EnvironmentName,ParameterValue=Lab02 \
            ParameterKey=KeyPairName,ParameterValue=$KEY_PAIR_NAME \
            ParameterKey=BastionSSHLocation,ParameterValue=$BASTION_CIDR

    echo -e "${YELLOW}Waiting for stack creation to complete...${NC}"
    echo -e "${YELLOW}This may take 5-7 minutes (NAT Gateways take time to provision)...${NC}"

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

# Get bastion host IP
BASTION_IP=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs[?OutputKey==`BastionHostPublicIP`].OutputValue' \
    --output text)

PRIVATE_IP_1=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs[?OutputKey==`PrivateInstance1IP`].OutputValue' \
    --output text)

echo ""
echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}Quick Access Commands:${NC}"
echo -e "${GREEN}======================================${NC}"
echo -e "SSH to Bastion Host:"
echo -e "${YELLOW}  ssh -i $KEY_PAIR_NAME.pem ec2-user@$BASTION_IP${NC}"
echo ""
echo -e "From Bastion, SSH to Private Instance:"
echo -e "${YELLOW}  ssh ec2-user@$PRIVATE_IP_1${NC}"
echo ""
echo -e "Test internet access from private instance:"
echo -e "${YELLOW}  curl -I https://www.amazon.com${NC}"
echo ""

echo -e "${RED}======================================${NC}"
echo -e "${RED}COST REMINDER${NC}"
echo -e "${RED}======================================${NC}"
echo -e "${YELLOW}NAT Gateways are running and incurring charges!${NC}"
echo -e "${YELLOW}Current rate: ~\$0.09/hour for 2 NAT Gateways${NC}"
echo -e "${YELLOW}Run './scripts/cleanup.sh' when done!${NC}"
echo -e "${RED}======================================${NC}"
echo ""

echo -e "${GREEN}Deployment Complete!${NC}"
