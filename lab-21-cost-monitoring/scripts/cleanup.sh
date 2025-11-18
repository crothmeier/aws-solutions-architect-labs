#!/bin/bash

# Lab 21 Cleanup Script
# Removes all Cost Monitoring resources

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
STACK_NAME="${STACK_NAME:-lab21-cost-monitoring}"
REGION="${AWS_REGION:-us-east-1}"
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)

echo -e "${YELLOW}======================================${NC}"
echo -e "${YELLOW}Lab 21: Cost Monitoring Cleanup${NC}"
echo -e "${YELLOW}======================================${NC}"
echo ""

echo -e "${RED}WARNING: This will delete all Lab 21 resources!${NC}"
read -p "Are you sure you want to continue? (yes/no) " -r
echo
if [[ ! $REPLY =~ ^[Yy][Ee][Ss]$ ]]; then
    echo -e "${YELLOW}Cleanup cancelled${NC}"
    exit 0
fi

# Delete CloudFormation stack
echo -e "${YELLOW}Deleting CloudFormation stack...${NC}"
STACK_EXISTS=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].StackName' \
    --output text 2>/dev/null || echo "NOT_FOUND")

if [ "$STACK_EXISTS" != "NOT_FOUND" ]; then
    aws cloudformation delete-stack \
        --stack-name $STACK_NAME \
        --region $REGION

    echo -e "${YELLOW}Waiting for stack deletion to complete...${NC}"
    aws cloudformation wait stack-delete-complete \
        --stack-name $STACK_NAME \
        --region $REGION

    echo -e "${GREEN}✓ CloudFormation stack deleted${NC}"
else
    echo -e "${YELLOW}Stack $STACK_NAME not found${NC}"
fi

# Delete AWS Budgets
echo -e "${YELLOW}Deleting AWS Budgets...${NC}"
BUDGETS=$(aws budgets describe-budgets \
    --account-id $ACCOUNT_ID \
    --query 'Budgets[?contains(BudgetName, `Lab21`)].BudgetName' \
    --output text 2>/dev/null || echo "")

if [ ! -z "$BUDGETS" ]; then
    for BUDGET_NAME in $BUDGETS; do
        echo -e "${YELLOW}Deleting budget: $BUDGET_NAME${NC}"
        aws budgets delete-budget \
            --account-id $ACCOUNT_ID \
            --budget-name $BUDGET_NAME
        echo -e "${GREEN}✓ Deleted budget: $BUDGET_NAME${NC}"
    done
else
    echo -e "${YELLOW}No Lab21 budgets found${NC}"
fi

# Clean up any remaining SNS subscriptions
echo -e "${YELLOW}Checking for pending SNS subscriptions...${NC}"
SUBSCRIPTIONS=$(aws sns list-subscriptions \
    --region $REGION \
    --query 'Subscriptions[?contains(TopicArn, `Lab21`)].SubscriptionArn' \
    --output text 2>/dev/null || echo "")

if [ ! -z "$SUBSCRIPTIONS" ]; then
    for SUB_ARN in $SUBSCRIPTIONS; do
        if [[ $SUB_ARN != *"PendingConfirmation"* ]]; then
            echo -e "${YELLOW}Unsubscribing: $SUB_ARN${NC}"
            aws sns unsubscribe --subscription-arn $SUB_ARN --region $REGION
        fi
    done
    echo -e "${GREEN}✓ Cleaned up SNS subscriptions${NC}"
fi

# Clean up CloudWatch Logs
echo -e "${YELLOW}Deleting CloudWatch log groups...${NC}"
LOG_GROUPS=$(aws logs describe-log-groups \
    --region $REGION \
    --query 'logGroups[?contains(logGroupName, `/aws/lambda/Lab21`)].logGroupName' \
    --output text 2>/dev/null || echo "")

if [ ! -z "$LOG_GROUPS" ]; then
    for LOG_GROUP in $LOG_GROUPS; do
        echo -e "${YELLOW}Deleting log group: $LOG_GROUP${NC}"
        aws logs delete-log-group \
            --log-group-name $LOG_GROUP \
            --region $REGION
    done
    echo -e "${GREEN}✓ Deleted CloudWatch log groups${NC}"
else
    echo -e "${YELLOW}No Lab21 log groups found${NC}"
fi

echo ""
echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}Cleanup Complete!${NC}"
echo -e "${GREEN}======================================${NC}"
echo ""
echo -e "${YELLOW}Note: The following cannot be automated and should be manually checked:${NC}"
echo -e "1. Cost allocation tags remain active until manually deactivated"
echo -e "2. Cost Explorer data is retained (no cleanup needed)"
echo -e "3. Historical cost data remains in billing console"
echo ""
echo -e "${GREEN}All Lab 21 resources have been removed!${NC}"
echo ""
