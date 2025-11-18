#!/bin/bash
# Lab 07 Testing Script
set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

STACK_NAME="${STACK_NAME:-lab07-alb-asg}"
REGION="${AWS_REGION:-us-east-1}"

echo -e "${BLUE}======================================${NC}"
echo -e "${BLUE}Lab 07: ALB with ASG Tests${NC}"
echo -e "${BLUE}======================================${NC}"
echo ""

TESTS_PASSED=0
TESTS_FAILED=0

test_check() {
    if [ $1 -eq 0 ]; then
        echo -e "${GREEN}✓ $2${NC}"
        ((TESTS_PASSED++))
    else
        echo -e "${RED}✗ $2${NC}"
        ((TESTS_FAILED++))
    fi
}

# Test 1: Stack exists
echo -e "${YELLOW}Test 1: Checking stack...${NC}"
STACK_STATUS=$(aws cloudformation describe-stacks --stack-name $STACK_NAME --region $REGION \
    --query 'Stacks[0].StackStatus' --output text 2>/dev/null || echo "NONE")
test_check $([ "$STACK_STATUS" == "CREATE_COMPLETE" ] || [ "$STACK_STATUS" == "UPDATE_COMPLETE" ] && echo 0 || echo 1) \
    "Stack status: $STACK_STATUS"

# Get ALB and TG ARNs
ALB_ARN=$(aws cloudformation describe-stacks --stack-name $STACK_NAME --region $REGION \
    --query 'Stacks[0].Outputs[?OutputKey==`LoadBalancerARN`].OutputValue' --output text)
TG_ARN=$(aws cloudformation describe-stacks --stack-name $STACK_NAME --region $REGION \
    --query 'Stacks[0].Outputs[?OutputKey==`TargetGroupARN`].OutputValue' --output text)
ALB_DNS=$(aws cloudformation describe-stacks --stack-name $STACK_NAME --region $REGION \
    --query 'Stacks[0].Outputs[?OutputKey==`LoadBalancerDNS`].OutputValue' --output text)

# Test 2: ALB active
echo -e "${YELLOW}Test 2: Checking ALB state...${NC}"
ALB_STATE=$(aws elbv2 describe-load-balancers --load-balancer-arns $ALB_ARN --region $REGION \
    --query 'LoadBalancers[0].State.Code' --output text)
test_check $([ "$ALB_STATE" == "active" ] && echo 0 || echo 1) "ALB state: $ALB_STATE"

# Test 3: Target Group healthy targets
echo -e "${YELLOW}Test 3: Checking healthy targets...${NC}"
HEALTHY_COUNT=$(aws elbv2 describe-target-health --target-group-arn $TG_ARN --region $REGION \
    --query 'TargetHealthDescriptions[?TargetHealth.State==`healthy`] | length(@)' --output text)
test_check $([ "$HEALTHY_COUNT" -ge 2 ] && echo 0 || echo 1) "$HEALTHY_COUNT healthy targets (expected >= 2)"

# Test 4: ALB DNS resolves
echo -e "${YELLOW}Test 4: Testing ALB DNS resolution...${NC}"
if timeout 5 curl -s -o /dev/null -w "%{http_code}" http://$ALB_DNS | grep -q "200"; then
    test_check 0 "ALB responds with HTTP 200"
else
    test_check 1 "ALB not responding or HTTP error"
fi

# Test 5: Load distribution
echo -e "${YELLOW}Test 5: Testing load distribution...${NC}"
INSTANCE_IDS=$(for i in {1..5}; do curl -s http://$ALB_DNS 2>/dev/null | grep -o "i-[a-z0-9]*" | head -1; done | sort -u | wc -l)
test_check $([ "$INSTANCE_IDS" -ge 1 ] && echo 0 || echo 1) "Traffic distributed to $INSTANCE_IDS unique instance(s)"

echo ""
echo -e "${BLUE}======================================${NC}"
echo -e "${BLUE}Test Summary${NC}"
echo -e "${BLUE}======================================${NC}"
echo -e "${GREEN}Passed: $TESTS_PASSED${NC}"
echo -e "${RED}Failed: $TESTS_FAILED${NC}"
echo ""

if [ $TESTS_FAILED -eq 0 ]; then
    echo -e "${GREEN}All tests passed! ✓${NC}"
    echo ""
    echo -e "${BLUE}Application URL: http://$ALB_DNS${NC}"
    exit 0
else
    echo -e "${RED}Some tests failed${NC}"
    exit 1
fi
