#!/bin/bash

# Lab 21 Test Script
# Validates Cost Monitoring infrastructure

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
STACK_NAME="${STACK_NAME:-lab21-cost-monitoring}"
REGION="${AWS_REGION:-us-east-1}"

echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}Lab 21: Cost Monitoring Tests${NC}"
echo -e "${GREEN}======================================${NC}"
echo ""

TESTS_PASSED=0
TESTS_FAILED=0

# Test 1: Check if stack exists
echo -e "${YELLOW}Test 1: Checking CloudFormation stack...${NC}"
STACK_STATUS=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].StackStatus' \
    --output text 2>/dev/null || echo "NOT_FOUND")

if [ "$STACK_STATUS" == "CREATE_COMPLETE" ] || [ "$STACK_STATUS" == "UPDATE_COMPLETE" ]; then
    echo -e "${GREEN}✓ Stack exists and is in good state: $STACK_STATUS${NC}"
    ((TESTS_PASSED++))
else
    echo -e "${RED}✗ Stack not found or in bad state: $STACK_STATUS${NC}"
    ((TESTS_FAILED++))
fi

# Test 2: Check SNS topics
echo -e "${YELLOW}Test 2: Checking SNS topics...${NC}"
SNS_TOPICS=$(aws sns list-topics --region $REGION --query 'Topics[*].TopicArn' --output text | grep -c "Lab21" || echo "0")

if [ "$SNS_TOPICS" -ge 3 ]; then
    echo -e "${GREEN}✓ Found $SNS_TOPICS SNS topics${NC}"
    ((TESTS_PASSED++))
else
    echo -e "${RED}✗ Expected 3 SNS topics, found $SNS_TOPICS${NC}"
    ((TESTS_FAILED++))
fi

# Test 3: Check CloudWatch alarms
echo -e "${YELLOW}Test 3: Checking CloudWatch billing alarms...${NC}"
ALARMS=$(aws cloudwatch describe-alarms \
    --region $REGION \
    --query 'MetricAlarms[?contains(AlarmName, `Lab21-Billing`)].AlarmName' \
    --output text | wc -w)

if [ "$ALARMS" -ge 3 ]; then
    echo -e "${GREEN}✓ Found $ALARMS CloudWatch alarms${NC}"
    ((TESTS_PASSED++))
else
    echo -e "${RED}✗ Expected 3 CloudWatch alarms, found $ALARMS${NC}"
    ((TESTS_FAILED++))
fi

# Test 4: Check Lambda functions
echo -e "${YELLOW}Test 4: Checking Lambda functions...${NC}"
LAMBDA_FUNCTIONS=$(aws lambda list-functions \
    --region $REGION \
    --query 'Functions[?contains(FunctionName, `Lab21`)].FunctionName' \
    --output text | wc -w)

if [ "$LAMBDA_FUNCTIONS" -ge 2 ]; then
    echo -e "${GREEN}✓ Found $LAMBDA_FUNCTIONS Lambda functions${NC}"
    ((TESTS_PASSED++))
else
    echo -e "${RED}✗ Expected 2 Lambda functions, found $LAMBDA_FUNCTIONS${NC}"
    ((TESTS_FAILED++))
fi

# Test 5: Check EventBridge rules
echo -e "${YELLOW}Test 5: Checking EventBridge schedules...${NC}"
RULES=$(aws events list-rules \
    --region $REGION \
    --query 'Rules[?contains(Name, `Lab21`)].Name' \
    --output text | wc -w)

if [ "$RULES" -ge 2 ]; then
    echo -e "${GREEN}✓ Found $RULES EventBridge rules${NC}"
    ((TESTS_PASSED++))
else
    echo -e "${RED}✗ Expected 2 EventBridge rules, found $RULES${NC}"
    ((TESTS_FAILED++))
fi

# Test 6: Check IAM role
echo -e "${YELLOW}Test 6: Checking IAM role for Lambda...${NC}"
ROLE_EXISTS=$(aws iam get-role \
    --role-name Lab21-CostReport-Lambda-Role \
    --query 'Role.RoleName' \
    --output text 2>/dev/null || echo "NOT_FOUND")

if [ "$ROLE_EXISTS" != "NOT_FOUND" ]; then
    echo -e "${GREEN}✓ IAM role exists${NC}"
    ((TESTS_PASSED++))
else
    echo -e "${RED}✗ IAM role not found${NC}"
    ((TESTS_FAILED++))
fi

# Test 7: Test daily cost report function
echo -e "${YELLOW}Test 7: Testing daily cost report Lambda function...${NC}"
DAILY_FUNCTION=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs[?OutputKey==`DailyCostReportFunctionArn`].OutputValue' \
    --output text 2>/dev/null | awk -F: '{print $NF}')

if [ ! -z "$DAILY_FUNCTION" ]; then
    INVOKE_RESULT=$(aws lambda invoke \
        --function-name $DAILY_FUNCTION \
        --region $REGION \
        /tmp/test-daily-output.json \
        --query 'StatusCode' \
        --output text 2>/dev/null || echo "500")

    if [ "$INVOKE_RESULT" == "200" ]; then
        echo -e "${GREEN}✓ Daily cost report function executed successfully${NC}"
        ((TESTS_PASSED++))
    else
        echo -e "${RED}✗ Daily cost report function failed with status: $INVOKE_RESULT${NC}"
        ((TESTS_FAILED++))
    fi
else
    echo -e "${YELLOW}⚠ Daily cost report function not found in outputs${NC}"
    ((TESTS_FAILED++))
fi

# Test 8: Test weekly cost summary function
echo -e "${YELLOW}Test 8: Testing weekly cost summary Lambda function...${NC}"
WEEKLY_FUNCTION=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs[?OutputKey==`WeeklyCostSummaryFunctionArn`].OutputValue' \
    --output text 2>/dev/null | awk -F: '{print $NF}')

if [ ! -z "$WEEKLY_FUNCTION" ]; then
    INVOKE_RESULT=$(aws lambda invoke \
        --function-name $WEEKLY_FUNCTION \
        --region $REGION \
        /tmp/test-weekly-output.json \
        --query 'StatusCode' \
        --output text 2>/dev/null || echo "500")

    if [ "$INVOKE_RESULT" == "200" ]; then
        echo -e "${GREEN}✓ Weekly cost summary function executed successfully${NC}"
        ((TESTS_PASSED++))
    else
        echo -e "${RED}✗ Weekly cost summary function failed with status: $INVOKE_RESULT${NC}"
        ((TESTS_FAILED++))
    fi
else
    echo -e "${YELLOW}⚠ Weekly cost summary function not found in outputs${NC}"
    ((TESTS_FAILED++))
fi

# Test 9: Check if billing metrics are enabled
echo -e "${YELLOW}Test 9: Checking if billing metrics are available...${NC}"
BILLING_METRICS=$(aws cloudwatch list-metrics \
    --namespace AWS/Billing \
    --region $REGION \
    --query 'Metrics[0].MetricName' \
    --output text 2>/dev/null || echo "NOT_FOUND")

if [ "$BILLING_METRICS" != "NOT_FOUND" ]; then
    echo -e "${GREEN}✓ Billing metrics are available${NC}"
    ((TESTS_PASSED++))
else
    echo -e "${YELLOW}⚠ Billing metrics not available (may need to enable in Account settings)${NC}"
    ((TESTS_FAILED++))
fi

# Test 10: Check Cost Explorer access
echo -e "${YELLOW}Test 10: Checking Cost Explorer API access...${NC}"
END_DATE=$(date +%Y-%m-%d)
START_DATE=$(date -d '1 day ago' +%Y-%m-%d)

CE_ACCESS=$(aws ce get-cost-and-usage \
    --time-period Start=$START_DATE,End=$END_DATE \
    --granularity DAILY \
    --metrics BlendedCost \
    --region us-east-1 \
    --query 'ResultsByTime[0].Total.BlendedCost.Amount' \
    --output text 2>/dev/null || echo "ERROR")

if [ "$CE_ACCESS" != "ERROR" ]; then
    echo -e "${GREEN}✓ Cost Explorer API is accessible${NC}"
    ((TESTS_PASSED++))
else
    echo -e "${YELLOW}⚠ Cost Explorer may not be enabled or has no data yet${NC}"
    echo -e "${YELLOW}  Enable at: https://console.aws.amazon.com/cost-management/home#/cost-explorer${NC}"
    ((TESTS_FAILED++))
fi

# Summary
echo ""
echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}Test Summary${NC}"
echo -e "${GREEN}======================================${NC}"
echo -e "Tests Passed: ${GREEN}$TESTS_PASSED${NC}"
echo -e "Tests Failed: ${RED}$TESTS_FAILED${NC}"
echo -e "Total Tests:  $((TESTS_PASSED + TESTS_FAILED))"
echo ""

if [ $TESTS_FAILED -eq 0 ]; then
    echo -e "${GREEN}✓ All tests passed!${NC}"
    exit 0
else
    echo -e "${YELLOW}⚠ Some tests failed. Review the output above.${NC}"
    exit 1
fi
