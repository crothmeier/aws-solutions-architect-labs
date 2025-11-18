#!/bin/bash

# Lab 02 Test Script
# Validates Multi-Tier VPC with NAT Gateway and Bastion Host deployment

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
echo -e "${GREEN}Lab 02: Validation Tests${NC}"
echo -e "${GREEN}======================================${NC}"
echo ""

# Test counter
TESTS_PASSED=0
TESTS_FAILED=0

# Helper function to run test
run_test() {
    local test_name="$1"
    local test_command="$2"

    echo -n "Testing: $test_name... "

    if eval "$test_command" > /dev/null 2>&1; then
        echo -e "${GREEN}✓ PASS${NC}"
        ((TESTS_PASSED++))
        return 0
    else
        echo -e "${RED}✗ FAIL${NC}"
        ((TESTS_FAILED++))
        return 1
    fi
}

# Get stack outputs
echo -e "${YELLOW}Retrieving stack information...${NC}"

VPC_ID=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs[?OutputKey==`VPCId`].OutputValue' \
    --output text 2>/dev/null || echo "")

if [ -z "$VPC_ID" ]; then
    echo -e "${RED}Error: Stack $STACK_NAME not found or no outputs available${NC}"
    exit 1
fi

echo -e "${GREEN}VPC ID: $VPC_ID${NC}"
echo ""

# Test 1: VPC exists
run_test "VPC exists" \
    "aws ec2 describe-vpcs --vpc-ids $VPC_ID --region $REGION"

# Test 2: Internet Gateway attached
run_test "Internet Gateway attached" \
    "aws ec2 describe-internet-gateways --filters 'Name=attachment.vpc-id,Values=$VPC_ID' --region $REGION --query 'InternetGateways[0].InternetGatewayId'"

# Test 3: Public subnets exist
run_test "Public subnets (2) exist" \
    "[ \$(aws ec2 describe-subnets --filters 'Name=vpc-id,Values=$VPC_ID' 'Name=tag:Type,Values=Public' --region $REGION --query 'length(Subnets)' --output text) -eq 2 ]"

# Test 4: Private subnets exist
run_test "Private subnets (2) exist" \
    "[ \$(aws ec2 describe-subnets --filters 'Name=vpc-id,Values=$VPC_ID' 'Name=tag:Type,Values=Private' --region $REGION --query 'length(Subnets)' --output text) -eq 2 ]"

# Test 5: NAT Gateways deployed
NAT_COUNT=$(aws ec2 describe-nat-gateways \
    --filter "Name=vpc-id,Values=$VPC_ID" "Name=state,Values=available" \
    --region $REGION \
    --query 'length(NatGateways)' \
    --output text 2>/dev/null || echo "0")

run_test "NAT Gateways (2) deployed" \
    "[ $NAT_COUNT -eq 2 ]"

# Test 6: Elastic IPs for NAT Gateways
EIP_COUNT=$(aws ec2 describe-addresses \
    --filters "Name=domain,Values=vpc" \
    --region $REGION \
    --query 'length(Addresses[?AssociationId!=`null`])' \
    --output text 2>/dev/null || echo "0")

run_test "Elastic IPs allocated" \
    "[ $EIP_COUNT -ge 2 ]"

# Test 7: Bastion host running
BASTION_STATE=$(aws ec2 describe-instances \
    --filters "Name=vpc-id,Values=$VPC_ID" "Name=tag:Name,Values=*Bastion*" \
    --region $REGION \
    --query 'Reservations[0].Instances[0].State.Name' \
    --output text 2>/dev/null || echo "")

run_test "Bastion host running" \
    "[ '$BASTION_STATE' = 'running' ]"

# Test 8: Private instances running
PRIVATE_COUNT=$(aws ec2 describe-instances \
    --filters "Name=vpc-id,Values=$VPC_ID" "Name=tag:Name,Values=*Private*" "Name=instance-state-name,Values=running" \
    --region $REGION \
    --query 'length(Reservations[*].Instances[*])' \
    --output text 2>/dev/null || echo "0")

run_test "Private instances (2) running" \
    "[ $PRIVATE_COUNT -eq 2 ]"

# Test 9: Private route tables point to NAT Gateways
PRIVATE_RT_COUNT=$(aws ec2 describe-route-tables \
    --filters "Name=vpc-id,Values=$VPC_ID" "Name=tag:Name,Values=*Private*" \
    --region $REGION \
    --query 'length(RouteTables[?Routes[?NatGatewayId!=`null`]])' \
    --output text 2>/dev/null || echo "0")

run_test "Private route tables route to NAT Gateway" \
    "[ $PRIVATE_RT_COUNT -eq 2 ]"

# Test 10: Public route table points to Internet Gateway
PUBLIC_RT_COUNT=$(aws ec2 describe-route-tables \
    --filters "Name=vpc-id,Values=$VPC_ID" "Name=tag:Name,Values=*Public*" \
    --region $REGION \
    --query 'length(RouteTables[?Routes[?GatewayId!=`null` && GatewayId!=`local`]])' \
    --output text 2>/dev/null || echo "0")

run_test "Public route table routes to Internet Gateway" \
    "[ $PUBLIC_RT_COUNT -eq 1 ]"

# Test 11: Security groups configured
SG_COUNT=$(aws ec2 describe-security-groups \
    --filters "Name=vpc-id,Values=$VPC_ID" \
    --region $REGION \
    --query 'length(SecurityGroups[?GroupName!=`default`])' \
    --output text 2>/dev/null || echo "0")

run_test "Security groups created" \
    "[ $SG_COUNT -ge 2 ]"

# Test 12: Bastion has public IP
BASTION_IP=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs[?OutputKey==`BastionHostPublicIP`].OutputValue' \
    --output text 2>/dev/null || echo "")

run_test "Bastion has public IP" \
    "[ -n '$BASTION_IP' ]"

# Summary
echo ""
echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}Test Summary${NC}"
echo -e "${GREEN}======================================${NC}"
echo -e "Tests Passed: ${GREEN}$TESTS_PASSED${NC}"
echo -e "Tests Failed: ${RED}$TESTS_FAILED${NC}"
echo ""

if [ $TESTS_FAILED -eq 0 ]; then
    echo -e "${GREEN}✓ All tests passed!${NC}"
    echo ""
    echo -e "${YELLOW}Next Steps:${NC}"
    echo "1. SSH to bastion host: ssh -i your-key.pem ec2-user@$BASTION_IP"
    echo "2. From bastion, access private instances"
    echo "3. Test internet connectivity from private instances via NAT Gateway"
    echo ""
    exit 0
else
    echo -e "${RED}✗ Some tests failed${NC}"
    echo -e "${YELLOW}Check the CloudFormation stack for errors:${NC}"
    echo "  aws cloudformation describe-stack-events --stack-name $STACK_NAME --region $REGION"
    echo ""
    exit 1
fi
