#!/bin/bash

# Lab 03 Test Script

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

STACK_NAME="${STACK_NAME:-lab03-vpc-peering-tgw}"
REGION="${AWS_REGION:-us-east-1}"

echo -e "${GREEN}======================================"
echo "Lab 03: Validation Tests"
echo -e "======================================${NC}"

TESTS_PASSED=0
TESTS_FAILED=0

run_test() {
    echo -n "Testing: $1... "
    if eval "$2" > /dev/null 2>&1; then
        echo -e "${GREEN}✓ PASS${NC}"
        ((TESTS_PASSED++))
    else
        echo -e "${RED}✗ FAIL${NC}"
        ((TESTS_FAILED++))
    fi
}

# Get stack info
VPC_A=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME --region $REGION \
    --query 'Stacks[0].Outputs[?OutputKey==`VPCAId`].OutputValue' \
    --output text 2>/dev/null || echo "")

if [ -z "$VPC_A" ]; then
    echo -e "${RED}Error: Stack not found${NC}"
    exit 1
fi

# Test VPCs
run_test "VPC A exists" \
    "aws ec2 describe-vpcs --vpc-ids $VPC_A --region $REGION"

run_test "VPC B exists" \
    "aws ec2 describe-vpcs --filters 'Name=tag:Name,Values=*VPC-B*' --region $REGION"

run_test "VPC C exists" \
    "aws ec2 describe-vpcs --filters 'Name=tag:Name,Values=*VPC-C*' --region $REGION"

# Test instances
run_test "Instances running (3)" \
    "[ \$(aws ec2 describe-instances --filters 'Name=tag:Lab,Values=Lab03' 'Name=instance-state-name,Values=running' --region $REGION --query 'length(Reservations[*].Instances[*])' --output text) -eq 3 ]"

# Test peering connections
PEERING_COUNT=$(aws ec2 describe-vpc-peering-connections \
    --filters 'Name=status-code,Values=active' 'Name=tag:Name,Values=*Lab03*' \
    --region $REGION --query 'length(VpcPeeringConnections)' --output text 2>/dev/null || echo "0")

if [ $PEERING_COUNT -gt 0 ]; then
    run_test "VPC Peering connections active" "[ $PEERING_COUNT -ge 1 ]"
fi

# Test Transit Gateway
TGW_COUNT=$(aws ec2 describe-transit-gateways \
    --filters 'Name=tag:Name,Values=*Lab03*' \
    --region $REGION --query 'length(TransitGateways)' --output text 2>/dev/null || echo "0")

if [ $TGW_COUNT -gt 0 ]; then
    run_test "Transit Gateway exists" "[ $TGW_COUNT -ge 1 ]"

    TGW_ATTACH=$(aws ec2 describe-transit-gateway-attachments \
        --filters 'Name=state,Values=available' \
        --region $REGION --query 'length(TransitGatewayAttachments)' --output text)

    run_test "Transit Gateway attachments (3)" "[ $TGW_ATTACH -eq 3 ]"
fi

# Summary
echo ""
echo -e "${GREEN}======================================"
echo "Test Summary"
echo -e "======================================${NC}"
echo -e "Passed: ${GREEN}$TESTS_PASSED${NC}"
echo -e "Failed: ${RED}$TESTS_FAILED${NC}"

if [ $TESTS_FAILED -eq 0 ]; then
    echo -e "${GREEN}✓ All tests passed${NC}"
    exit 0
else
    echo -e "${RED}✗ Some tests failed${NC}"
    exit 1
fi
