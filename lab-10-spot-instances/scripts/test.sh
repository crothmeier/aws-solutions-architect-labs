#!/bin/bash
# Lab 10: Spot Instances Testing
set -e

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

STACK_NAME="${STACK_NAME:-lab10-spot-instances}"
REGION="${AWS_REGION:-us-east-1}"

echo -e "${BLUE}Lab 10: Spot Instances Tests${NC}\n"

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

# Get ASG name
ASG_NAME=$(aws cloudformation describe-stacks --stack-name $STACK_NAME --region $REGION \
  --query 'Stacks[0].Outputs[?OutputKey==`AutoScalingGroupName`].OutputValue' --output text)

# Test 1: ASG exists
echo -e "${YELLOW}Test 1: Checking ASG...${NC}"
ASG_EXISTS=$(aws autoscaling describe-auto-scaling-groups --auto-scaling-group-names $ASG_NAME --region $REGION \
  --query 'AutoScalingGroups[0].AutoScalingGroupName' --output text 2>/dev/null || echo "NONE")
test_check $([ "$ASG_EXISTS" != "NONE" ] && echo 0 || echo 1) "ASG exists"

# Test 2: Check instance mix
echo -e "${YELLOW}Test 2: Checking instance mix...${NC}"
INSTANCE_COUNT=$(aws autoscaling describe-auto-scaling-groups --auto-scaling-group-names $ASG_NAME --region $REGION \
  --query 'AutoScalingGroups[0].Instances | length(@)' --output text)
test_check $([ "$INSTANCE_COUNT" -ge 2 ] && echo 0 || echo 1) "$INSTANCE_COUNT instances running"

# Test 3: Verify Spot instances
echo -e "${YELLOW}Test 3: Checking for Spot instances...${NC}"
SPOT_COUNT=$(aws ec2 describe-instances \
  --filters "Name=tag:aws:autoscaling:groupName,Values=$ASG_NAME" "Name=instance-lifecycle,Values=spot" \
  --query 'Reservations[].Instances[].InstanceId | length(@)' --output text --region $REGION)
test_check $([ "$SPOT_COUNT" -ge 1 ] && echo 0 || echo 1) "$SPOT_COUNT Spot instances detected"

# Test 4: Check On-Demand base capacity
echo -e "${YELLOW}Test 4: Checking On-Demand base...${NC}"
ONDEMAND_COUNT=$(aws ec2 describe-instances \
  --filters "Name=tag:aws:autoscaling:groupName,Values=$ASG_NAME" "Name=instance-lifecycle,Values=normal" \
  --query 'Reservations[].Instances[].InstanceId | length(@)' --output text --region $REGION 2>/dev/null || echo "0")
test_check $([ "$ONDEMAND_COUNT" -ge 1 ] && echo 0 || echo 1) "$ONDEMAND_COUNT On-Demand instances (base capacity)"

# Test 5: ALB responding
echo -e "${YELLOW}Test 5: Checking ALB...${NC}"
ALB_DNS=$(aws cloudformation describe-stacks --stack-name $STACK_NAME --region $REGION \
  --query 'Stacks[0].Outputs[?OutputKey==`LoadBalancerDNS`].OutputValue' --output text)
if timeout 5 curl -s -o /dev/null -w "%{http_code}" http://$ALB_DNS | grep -q "200"; then
    test_check 0 "ALB responding"
else
    test_check 1 "ALB not responding (may need more time)"
fi

echo ""
echo -e "${BLUE}Instance Details:${NC}"
aws autoscaling describe-auto-scaling-groups --auto-scaling-group-names $ASG_NAME --region $REGION \
  --query 'AutoScalingGroups[0].Instances[].[InstanceId,InstanceType,LifecycleState]' --output table

echo ""
echo -e "${GREEN}Passed: $TESTS_PASSED${NC}"
echo -e "${RED}Failed: $TESTS_FAILED${NC}"
echo ""
echo -e "${YELLOW}Cost Savings:${NC} Run python3 cost-calculator/estimate.py"
[ $TESTS_FAILED -eq 0 ] && exit 0 || exit 1
