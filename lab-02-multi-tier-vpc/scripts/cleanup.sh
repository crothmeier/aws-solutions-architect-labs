#!/bin/bash

# Lab 02 Cleanup Script
# Deletes Multi-Tier VPC with NAT Gateway and Bastion Host

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
STACK_NAME="${STACK_NAME:-lab02-multi-tier-vpc}"
REGION="${AWS_REGION:-us-east-1}"

echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}Lab 02: Cleanup${NC}"
echo -e "${GREEN}======================================${NC}"
echo ""

# Check if stack exists
STACK_STATUS=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].StackStatus' \
    --output text 2>/dev/null || echo "DOES_NOT_EXIST")

if [ "$STACK_STATUS" = "DOES_NOT_EXIST" ]; then
    echo -e "${YELLOW}Stack $STACK_NAME does not exist. Nothing to clean up.${NC}"
    exit 0
fi

echo -e "${YELLOW}Stack $STACK_NAME found with status: $STACK_STATUS${NC}"
echo ""

# Get NAT Gateway count for cost info
VPC_ID=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs[?OutputKey==`VPCId`].OutputValue' \
    --output text 2>/dev/null || echo "")

if [ -n "$VPC_ID" ]; then
    NAT_COUNT=$(aws ec2 describe-nat-gateways \
        --filter "Name=vpc-id,Values=$VPC_ID" "Name=state,Values=available,pending" \
        --region $REGION \
        --query 'length(NatGateways)' \
        --output text 2>/dev/null || echo "0")

    echo -e "${YELLOW}Found $NAT_COUNT NAT Gateway(s) that will be deleted${NC}"
    echo ""
fi

# Confirmation
echo -e "${RED}WARNING: This will delete all resources in the stack including:${NC}"
echo "  - VPC and all subnets"
echo "  - NAT Gateways and Elastic IPs"
echo "  - Bastion Host and Private Instances"
echo "  - Security Groups and Route Tables"
echo ""

read -p "Are you sure you want to delete the stack? (yes/no) " -r
if [[ ! $REPLY =~ ^[Yy][Ee][Ss]$ ]]; then
    echo -e "${YELLOW}Cleanup cancelled${NC}"
    exit 0
fi

# Delete stack
echo -e "${YELLOW}Deleting stack: $STACK_NAME${NC}"
aws cloudformation delete-stack \
    --stack-name $STACK_NAME \
    --region $REGION

echo -e "${YELLOW}Waiting for stack deletion to complete...${NC}"
echo -e "${YELLOW}This may take 5-10 minutes (NAT Gateways take time to delete)...${NC}"

# Wait for deletion
aws cloudformation wait stack-delete-complete \
    --stack-name $STACK_NAME \
    --region $REGION 2>/dev/null

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ Stack deleted successfully${NC}"
else
    echo -e "${YELLOW}Checking deletion status...${NC}"
    FINAL_STATUS=$(aws cloudformation describe-stacks \
        --stack-name $STACK_NAME \
        --region $REGION \
        --query 'Stacks[0].StackStatus' \
        --output text 2>/dev/null || echo "DELETE_COMPLETE")

    if [ "$FINAL_STATUS" = "DELETE_COMPLETE" ]; then
        echo -e "${GREEN}✓ Stack deleted successfully${NC}"
    else
        echo -e "${RED}✗ Stack deletion failed with status: $FINAL_STATUS${NC}"
        echo -e "${YELLOW}Check the CloudFormation console for details${NC}"
        exit 1
    fi
fi

# Verify NAT Gateways are deleted
echo ""
echo -e "${YELLOW}Verifying NAT Gateways are deleted...${NC}"

REMAINING_NAT=$(aws ec2 describe-nat-gateways \
    --filter "Name=state,Values=available,pending,deleting" \
    --region $REGION \
    --query 'length(NatGateways)' \
    --output text 2>/dev/null || echo "0")

if [ "$REMAINING_NAT" -eq 0 ]; then
    echo -e "${GREEN}✓ All NAT Gateways deleted${NC}"
else
    echo -e "${YELLOW}Warning: $REMAINING_NAT NAT Gateway(s) still deleting${NC}"
    echo -e "${YELLOW}They will be fully deleted in a few minutes${NC}"
fi

# Verify Elastic IPs are released
echo -e "${YELLOW}Verifying Elastic IPs are released...${NC}"

REMAINING_EIP=$(aws ec2 describe-addresses \
    --filters "Name=tag:Lab,Values=Lab02" \
    --region $REGION \
    --query 'length(Addresses)' \
    --output text 2>/dev/null || echo "0")

if [ "$REMAINING_EIP" -eq 0 ]; then
    echo -e "${GREEN}✓ All Elastic IPs released${NC}"
else
    echo -e "${YELLOW}Warning: $REMAINING_EIP Elastic IP(s) found${NC}"
    echo -e "${YELLOW}Please verify they are released to avoid charges${NC}"

    # Show remaining EIPs
    aws ec2 describe-addresses \
        --filters "Name=tag:Lab,Values=Lab02" \
        --region $REGION \
        --query 'Addresses[*].[PublicIp,AllocationId]' \
        --output table
fi

echo ""
echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}Cleanup Complete!${NC}"
echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}All Lab 02 resources have been deleted${NC}"
echo ""
echo -e "${YELLOW}Remember to check AWS Console to verify:${NC}"
echo "  1. No NAT Gateways are running"
echo "  2. All Elastic IPs are released"
echo "  3. No EC2 instances are running"
echo ""
