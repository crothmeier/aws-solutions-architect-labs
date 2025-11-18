#!/bin/bash

# Lab 01 Test Script
# Validates the Basic VPC deployment

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

STACK_NAME="${STACK_NAME:-lab01-basic-vpc}"
REGION="${AWS_REGION:-us-east-1}"

echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}Lab 01: Running Validation Tests${NC}"
echo -e "${GREEN}======================================${NC}"
echo ""

# Check if stack exists
STACK_STATUS=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].StackStatus' \
    --output text 2>/dev/null || echo "DOES_NOT_EXIST")

if [ "$STACK_STATUS" == "DOES_NOT_EXIST" ]; then
    echo -e "${RED}✗ Stack does not exist${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Stack exists with status: $STACK_STATUS${NC}"

# Get VPC ID
VPC_ID=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs[?OutputKey==`VPCId`].OutputValue' \
    --output text)

echo -e "${GREEN}✓ VPC ID: $VPC_ID${NC}"

# Test 1: Verify VPC CIDR
VPC_CIDR=$(aws ec2 describe-vpcs \
    --vpc-ids $VPC_ID \
    --region $REGION \
    --query 'Vpcs[0].CidrBlock' \
    --output text)

if [ "$VPC_CIDR" == "10.0.0.0/16" ]; then
    echo -e "${GREEN}✓ VPC CIDR is correct: $VPC_CIDR${NC}"
else
    echo -e "${RED}✗ VPC CIDR is incorrect: $VPC_CIDR${NC}"
fi

# Test 2: Verify Subnets
SUBNET_COUNT=$(aws ec2 describe-subnets \
    --filters "Name=vpc-id,Values=$VPC_ID" \
    --region $REGION \
    --query 'length(Subnets)' \
    --output text)

if [ "$SUBNET_COUNT" == "4" ]; then
    echo -e "${GREEN}✓ All 4 subnets exist${NC}"
else
    echo -e "${RED}✗ Expected 4 subnets, found $SUBNET_COUNT${NC}"
fi

# Test 3: Verify Internet Gateway
IGW_COUNT=$(aws ec2 describe-internet-gateways \
    --filters "Name=attachment.vpc-id,Values=$VPC_ID" \
    --region $REGION \
    --query 'length(InternetGateways)' \
    --output text)

if [ "$IGW_COUNT" == "1" ]; then
    echo -e "${GREEN}✓ Internet Gateway attached${NC}"
else
    echo -e "${RED}✗ Internet Gateway not found${NC}"
fi

# Test 4: Verify Route Tables
RT_COUNT=$(aws ec2 describe-route-tables \
    --filters "Name=vpc-id,Values=$VPC_ID" \
    --region $REGION \
    --query 'length(RouteTables)' \
    --output text)

if [ "$RT_COUNT" -ge "2" ]; then
    echo -e "${GREEN}✓ Route tables exist (found $RT_COUNT)${NC}"
else
    echo -e "${RED}✗ Expected at least 2 route tables${NC}"
fi

# Test 5: Verify EC2 Instances
INSTANCE_COUNT=$(aws ec2 describe-instances \
    --filters "Name=vpc-id,Values=$VPC_ID" "Name=instance-state-name,Values=running,pending" \
    --region $REGION \
    --query 'length(Reservations[*].Instances[])' \
    --output text)

if [ "$INSTANCE_COUNT" -ge "1" ]; then
    echo -e "${GREEN}✓ EC2 instances running (found $INSTANCE_COUNT)${NC}"
else
    echo -e "${YELLOW}⚠ No EC2 instances found or not yet running${NC}"
fi

# Test 6: Check if public instance has public IP
PUBLIC_IP=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs[?OutputKey==`PublicInstance1IP`].OutputValue' \
    --output text)

if [ ! -z "$PUBLIC_IP" ] && [ "$PUBLIC_IP" != "None" ]; then
    echo -e "${GREEN}✓ Public instance has public IP: $PUBLIC_IP${NC}"

    # Test 7: Check if web server is responding (optional)
    HTTP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" --connect-timeout 5 http://$PUBLIC_IP 2>/dev/null || echo "000")
    if [ "$HTTP_STATUS" == "200" ]; then
        echo -e "${GREEN}✓ Web server is responding (HTTP 200)${NC}"
    else
        echo -e "${YELLOW}⚠ Web server not yet responding (may need more time)${NC}"
    fi
else
    echo -e "${YELLOW}⚠ Public IP not yet assigned${NC}"
fi

echo ""
echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}Validation Complete${NC}"
echo -e "${GREEN}======================================${NC}"
