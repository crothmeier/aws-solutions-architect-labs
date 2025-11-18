#!/bin/bash
# Lab 08 Testing Script
set -e

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

STACK_NAME="${STACK_NAME:-lab08-ecs-fargate}"
REGION="${AWS_REGION:-us-east-1}"

echo -e "${YELLOW}Lab 08: ECS Fargate Tests${NC}\n"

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

# Test 1: ECR Repository exists
echo -e "${YELLOW}Test 1: Checking ECR repository...${NC}"
ECR_URI=$(aws cloudformation describe-stacks --stack-name $STACK_NAME --region $REGION \
  --query 'Stacks[0].Outputs[?OutputKey==`ECRRepositoryURI`].OutputValue' --output text)
test_check $([ -n "$ECR_URI" ] && echo 0 || echo 1) "ECR repository exists"

# Test 2: ECS Cluster active
echo -e "${YELLOW}Test 2: Checking ECS cluster...${NC}"
CLUSTER_NAME=$(aws cloudformation describe-stacks --stack-name $STACK_NAME --region $REGION \
  --query 'Stacks[0].Outputs[?OutputKey==`ClusterName`].OutputValue' --output text)
CLUSTER_STATUS=$(aws ecs describe-clusters --clusters $CLUSTER_NAME --region $REGION \
  --query 'clusters[0].status' --output text)
test_check $([ "$CLUSTER_STATUS" == "ACTIVE" ] && echo 0 || echo 1) "ECS cluster active"

# Test 3: Service running
echo -e "${YELLOW}Test 3: Checking ECS service...${NC}"
SERVICE_NAME=$(aws cloudformation describe-stacks --stack-name $STACK_NAME --region $REGION \
  --query 'Stacks[0].Outputs[?OutputKey==`ServiceName`].OutputValue' --output text)
RUNNING_COUNT=$(aws ecs describe-services --cluster $CLUSTER_NAME --services $SERVICE_NAME --region $REGION \
  --query 'services[0].runningCount' --output text)
test_check $([ "$RUNNING_COUNT" -ge 1 ] && echo 0 || echo 1) "$RUNNING_COUNT tasks running"

# Test 4: ALB responding
echo -e "${YELLOW}Test 4: Checking ALB...${NC}"
ALB_DNS=$(aws cloudformation describe-stacks --stack-name $STACK_NAME --region $REGION \
  --query 'Stacks[0].Outputs[?OutputKey==`LoadBalancerDNS`].OutputValue' --output text)
if timeout 5 curl -s -o /dev/null -w "%{http_code}" http://$ALB_DNS | grep -q "200"; then
    test_check 0 "ALB responding"
else
    test_check 1 "ALB not responding"
fi

echo ""
echo -e "${GREEN}Passed: $TESTS_PASSED${NC}"
echo -e "${RED}Failed: $TESTS_FAILED${NC}"
[ $TESTS_FAILED -eq 0 ] && exit 0 || exit 1
