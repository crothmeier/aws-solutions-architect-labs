#!/bin/bash

# Lab 06 Testing Script
# Validates Auto Scaling deployment

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
STACK_NAME="${STACK_NAME:-lab06-ec2-autoscaling}"
REGION="${AWS_REGION:-us-east-1}"

echo -e "${BLUE}======================================${NC}"
echo -e "${BLUE}Lab 06: Auto Scaling Tests${NC}"
echo -e "${BLUE}======================================${NC}"
echo ""

# Test counter
TESTS_PASSED=0
TESTS_FAILED=0

# Test function
test_check() {
    if [ $1 -eq 0 ]; then
        echo -e "${GREEN}✓ $2${NC}"
        ((TESTS_PASSED++))
    else
        echo -e "${RED}✗ $2${NC}"
        ((TESTS_FAILED++))
    fi
}

# 1. Check if stack exists
echo -e "${YELLOW}Test 1: Checking CloudFormation stack...${NC}"
STACK_STATUS=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].StackStatus' \
    --output text 2>/dev/null || echo "NONE")

if [ "$STACK_STATUS" == "CREATE_COMPLETE" ] || [ "$STACK_STATUS" == "UPDATE_COMPLETE" ]; then
    test_check 0 "CloudFormation stack exists and is complete"
else
    test_check 1 "CloudFormation stack status: $STACK_STATUS"
    exit 1
fi

# Get ASG name
ASG_NAME=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs[?OutputKey==`AutoScalingGroupName`].OutputValue' \
    --output text)

echo -e "${BLUE}Auto Scaling Group: $ASG_NAME${NC}"
echo ""

# 2. Check Auto Scaling Group
echo -e "${YELLOW}Test 2: Checking Auto Scaling Group...${NC}"
ASG_EXISTS=$(aws autoscaling describe-auto-scaling-groups \
    --auto-scaling-group-names $ASG_NAME \
    --region $REGION \
    --query 'AutoScalingGroups[0].AutoScalingGroupName' \
    --output text 2>/dev/null || echo "NONE")

test_check $([ "$ASG_EXISTS" != "NONE" ] && echo 0 || echo 1) "Auto Scaling Group exists"

# 3. Check desired capacity
echo -e "${YELLOW}Test 3: Checking desired capacity...${NC}"
DESIRED_CAPACITY=$(aws autoscaling describe-auto-scaling-groups \
    --auto-scaling-group-names $ASG_NAME \
    --region $REGION \
    --query 'AutoScalingGroups[0].DesiredCapacity' \
    --output text)

test_check $([ "$DESIRED_CAPACITY" -ge 2 ] && echo 0 || echo 1) "Desired capacity is $DESIRED_CAPACITY (expected >= 2)"

# 4. Check running instances
echo -e "${YELLOW}Test 4: Checking running instances...${NC}"
INSTANCE_COUNT=$(aws autoscaling describe-auto-scaling-groups \
    --auto-scaling-group-names $ASG_NAME \
    --region $REGION \
    --query 'AutoScalingGroups[0].Instances[?LifecycleState==`InService`] | length(@)' \
    --output text)

test_check $([ "$INSTANCE_COUNT" -ge 2 ] && echo 0 || echo 1) "$INSTANCE_COUNT instances in service (expected >= 2)"

# 5. Check instances across multiple AZs
echo -e "${YELLOW}Test 5: Checking multi-AZ distribution...${NC}"
AZ_COUNT=$(aws autoscaling describe-auto-scaling-groups \
    --auto-scaling-group-names $ASG_NAME \
    --region $REGION \
    --query 'AutoScalingGroups[0].Instances[].AvailabilityZone | sort(@) | unique(@) | length(@)' \
    --output text)

test_check $([ "$AZ_COUNT" -ge 2 ] && echo 0 || echo 1) "Instances distributed across $AZ_COUNT AZs (expected >= 2)"

# 6. Check Launch Template
echo -e "${YELLOW}Test 6: Checking Launch Template...${NC}"
LT_ID=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs[?OutputKey==`LaunchTemplateId`].OutputValue' \
    --output text)

LT_EXISTS=$(aws ec2 describe-launch-templates \
    --launch-template-ids $LT_ID \
    --region $REGION \
    --query 'LaunchTemplates[0].LaunchTemplateId' \
    --output text 2>/dev/null || echo "NONE")

test_check $([ "$LT_EXISTS" != "NONE" ] && echo 0 || echo 1) "Launch Template exists"

# 7. Check CloudWatch Alarms
echo -e "${YELLOW}Test 7: Checking CloudWatch Alarms...${NC}"
HIGH_CPU_ALARM=$(aws cloudwatch describe-alarms \
    --alarm-name-prefix "Lab06-High-CPU" \
    --region $REGION \
    --query 'MetricAlarms[0].AlarmName' \
    --output text 2>/dev/null || echo "NONE")

test_check $([ "$HIGH_CPU_ALARM" != "NONE" ] && echo 0 || echo 1) "High CPU alarm exists"

LOW_CPU_ALARM=$(aws cloudwatch describe-alarms \
    --alarm-name-prefix "Lab06-Low-CPU" \
    --region $REGION \
    --query 'MetricAlarms[0].AlarmName' \
    --output text 2>/dev/null || echo "NONE")

test_check $([ "$LOW_CPU_ALARM" != "NONE" ] && echo 0 || echo 1) "Low CPU alarm exists"

# 8. Check Scaling Policies
echo -e "${YELLOW}Test 8: Checking Scaling Policies...${NC}"
POLICY_COUNT=$(aws autoscaling describe-policies \
    --auto-scaling-group-name $ASG_NAME \
    --region $REGION \
    --query 'ScalingPolicies | length(@)' \
    --output text)

test_check $([ "$POLICY_COUNT" -ge 1 ] && echo 0 || echo 1) "$POLICY_COUNT scaling policy/policies configured"

# 9. Check instance health
echo -e "${YELLOW}Test 9: Checking instance health...${NC}"
HEALTHY_INSTANCES=$(aws autoscaling describe-auto-scaling-groups \
    --auto-scaling-group-names $ASG_NAME \
    --region $REGION \
    --query 'AutoScalingGroups[0].Instances[?HealthStatus==`Healthy`] | length(@)' \
    --output text)

test_check $([ "$HEALTHY_INSTANCES" -ge 2 ] && echo 0 || echo 1) "$HEALTHY_INSTANCES healthy instances (expected >= 2)"

# 10. Check web server accessibility
echo -e "${YELLOW}Test 10: Checking web server accessibility...${NC}"
INSTANCE_IPS=$(aws ec2 describe-instances \
    --filters "Name=tag:aws:autoscaling:groupName,Values=$ASG_NAME" \
              "Name=instance-state-name,Values=running" \
    --region $REGION \
    --query 'Reservations[].Instances[].PublicIpAddress' \
    --output text)

if [ -z "$INSTANCE_IPS" ]; then
    test_check 1 "No running instances found with public IPs"
else
    ACCESSIBLE=0
    for IP in $INSTANCE_IPS; do
        if timeout 5 curl -s -o /dev/null -w "%{http_code}" http://$IP | grep -q "200"; then
            ACCESSIBLE=$((ACCESSIBLE + 1))
        fi
    done

    test_check $([ "$ACCESSIBLE" -ge 1 ] && echo 0 || echo 1) "$ACCESSIBLE instances accessible via HTTP"

    if [ "$ACCESSIBLE" -ge 1 ]; then
        echo -e "${GREEN}  Sample web page accessible at: http://$IP${NC}"
    fi
fi

# Summary
echo ""
echo -e "${BLUE}======================================${NC}"
echo -e "${BLUE}Test Summary${NC}"
echo -e "${BLUE}======================================${NC}"
echo -e "${GREEN}Tests Passed: $TESTS_PASSED${NC}"
echo -e "${RED}Tests Failed: $TESTS_FAILED${NC}"
echo ""

if [ $TESTS_FAILED -eq 0 ]; then
    echo -e "${GREEN}All tests passed! ✓${NC}"
    echo ""
    echo -e "${YELLOW}Next steps:${NC}"
    echo "1. Access web servers in browser:"
    for IP in $INSTANCE_IPS; do
        echo "   http://$IP"
    done
    echo ""
    echo "2. Test auto scaling by generating load:"
    echo "   SSH into an instance and run: stress-ng --cpu 2 --timeout 300s"
    echo ""
    echo "3. Monitor scaling activities:"
    echo "   aws autoscaling describe-scaling-activities --auto-scaling-group-name $ASG_NAME --max-records 10"
    exit 0
else
    echo -e "${RED}Some tests failed. Please check the output above.${NC}"
    exit 1
fi
