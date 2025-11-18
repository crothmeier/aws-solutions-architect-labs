#!/bin/bash
set -e

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

LAB_NAME=$(basename $(pwd))
STACK_NAME="${STACK_NAME:-$LAB_NAME}"
REGION="${AWS_REGION:-us-east-1}"

echo -e "${GREEN}=====================================${NC}"
echo -e "${GREEN}Testing $LAB_NAME${NC}"
echo -e "${GREEN}=====================================${NC}"

TESTS_PASSED=0
TESTS_FAILED=0

# Test 1: Check if stack exists
echo -e "${YELLOW}Test 1: Checking CloudFormation stack...${NC}"
STACK_STATUS=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].StackStatus' \
    --output text 2>/dev/null || echo "NOT_FOUND")

if [[ "$STACK_STATUS" == "CREATE_COMPLETE" || "$STACK_STATUS" == "UPDATE_COMPLETE" ]]; then
    echo -e "${GREEN}✓ Stack exists and is healthy${NC}"
    ((TESTS_PASSED++))
else
    echo -e "${RED}✗ Stack not found or unhealthy: $STACK_STATUS${NC}"
    ((TESTS_FAILED++))
fi

echo ""
echo -e "${GREEN}Test Summary${NC}"
echo -e "Tests Passed: ${GREEN}$TESTS_PASSED${NC}"
echo -e "Tests Failed: ${RED}$TESTS_FAILED${NC}"

[ $TESTS_FAILED -eq 0 ] && exit 0 || exit 1
