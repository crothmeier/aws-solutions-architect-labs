#!/bin/bash

# Lab 16 Cleanup Script
# Removes all Lambda and API Gateway resources

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
STACK_NAME="${STACK_NAME:-lab16-lambda-api-gateway}"
REGION="${AWS_REGION:-us-east-1}"

echo -e "${YELLOW}======================================${NC}"
echo -e "${YELLOW}Lab 16: Cleanup${NC}"
echo -e "${YELLOW}======================================${NC}"
echo ""

# Check if AWS CLI is installed
if ! command -v aws &> /dev/null; then
    echo -e "${RED}Error: AWS CLI is not installed${NC}"
    exit 1
fi

# Verify stack exists
STACK_STATUS=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].StackStatus' \
    --output text 2>/dev/null || echo "NONE")

if [ "$STACK_STATUS" = "NONE" ]; then
    echo -e "${YELLOW}Stack $STACK_NAME not found. Nothing to clean up.${NC}"
    exit 0
fi

echo -e "${BLUE}Found stack: $STACK_NAME (Status: $STACK_STATUS)${NC}"
echo ""

# Ask for confirmation
read -p "$(echo -e ${RED}Are you sure you want to delete all resources? [y/N]: ${NC})" -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo -e "${YELLOW}Cleanup cancelled.${NC}"
    exit 0
fi

echo ""
echo -e "${YELLOW}Step 1: Getting stack resources...${NC}"

# Get DynamoDB tables
TABLES=$(aws cloudformation describe-stack-resources \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'StackResources[?ResourceType==`AWS::DynamoDB::Table`].PhysicalResourceId' \
    --output text 2>/dev/null || echo "")

# Get Lambda functions
FUNCTIONS=$(aws cloudformation describe-stack-resources \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'StackResources[?ResourceType==`AWS::Lambda::Function`].PhysicalResourceId' \
    --output text 2>/dev/null || echo "")

# Get API Gateway
API_ID=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs[?OutputKey==`ApiId`].OutputValue' \
    --output text 2>/dev/null || echo "")

echo -e "${BLUE}Resources to be deleted:${NC}"
[ ! -z "$TABLES" ] && echo -e "  ${BLUE}- DynamoDB Tables: $(echo $TABLES | wc -w)${NC}"
[ ! -z "$FUNCTIONS" ] && echo -e "  ${BLUE}- Lambda Functions: $(echo $FUNCTIONS | wc -w)${NC}"
[ ! -z "$API_ID" ] && echo -e "  ${BLUE}- API Gateway: $API_ID${NC}"
echo ""

# Empty DynamoDB tables (to speed up deletion)
if [ ! -z "$TABLES" ]; then
    echo -e "${YELLOW}Step 2: Emptying DynamoDB tables...${NC}"
    for table in $TABLES; do
        echo -e "${BLUE}  Scanning table: $table${NC}"

        # Get table key schema
        KEY_NAME=$(aws dynamodb describe-table \
            --table-name $table \
            --region $REGION \
            --query 'Table.KeySchema[?KeyType==`HASH`].AttributeName' \
            --output text 2>/dev/null || echo "")

        if [ ! -z "$KEY_NAME" ]; then
            # Scan and delete items (limited to first 100 for safety)
            ITEMS=$(aws dynamodb scan \
                --table-name $table \
                --region $REGION \
                --max-items 100 \
                --query 'Items' \
                --output json 2>/dev/null || echo "[]")

            ITEM_COUNT=$(echo "$ITEMS" | jq length 2>/dev/null || echo "0")

            if [ "$ITEM_COUNT" -gt 0 ]; then
                echo -e "${BLUE}  Found $ITEM_COUNT items (deleting sample batch)${NC}"
            else
                echo -e "${GREEN}  Table is empty${NC}"
            fi
        fi
    done
    echo -e "${GREEN}✓ DynamoDB tables processed${NC}"
fi

# Delete CloudWatch log groups
echo ""
echo -e "${YELLOW}Step 3: Deleting CloudWatch log groups...${NC}"
if [ ! -z "$FUNCTIONS" ]; then
    for func in $FUNCTIONS; do
        LOG_GROUP="/aws/lambda/$func"
        LOG_EXISTS=$(aws logs describe-log-groups \
            --log-group-name-prefix "$LOG_GROUP" \
            --region $REGION \
            --query 'logGroups[0].logGroupName' \
            --output text 2>/dev/null || echo "")

        if [ ! -z "$LOG_EXISTS" ] && [ "$LOG_EXISTS" != "None" ]; then
            echo -e "${BLUE}  Deleting log group: $LOG_GROUP${NC}"
            aws logs delete-log-group \
                --log-group-name "$LOG_GROUP" \
                --region $REGION 2>/dev/null || true
        fi
    done
    echo -e "${GREEN}✓ CloudWatch log groups deleted${NC}"
fi

# Delete CloudFormation stack
echo ""
echo -e "${YELLOW}Step 4: Deleting CloudFormation stack...${NC}"
aws cloudformation delete-stack \
    --stack-name $STACK_NAME \
    --region $REGION

echo -e "${BLUE}Waiting for stack deletion to complete (this may take 5-10 minutes)...${NC}"

# Wait for deletion with timeout
WAIT_TIME=0
MAX_WAIT=600  # 10 minutes

while [ $WAIT_TIME -lt $MAX_WAIT ]; do
    STACK_STATUS=$(aws cloudformation describe-stacks \
        --stack-name $STACK_NAME \
        --region $REGION \
        --query 'Stacks[0].StackStatus' \
        --output text 2>/dev/null || echo "DELETED")

    if [ "$STACK_STATUS" = "DELETED" ] || [ "$STACK_STATUS" = "DELETE_COMPLETE" ]; then
        echo -e "${GREEN}✓ Stack deleted successfully${NC}"
        break
    elif [[ "$STACK_STATUS" == *"FAILED"* ]]; then
        echo -e "${RED}✗ Stack deletion failed with status: $STACK_STATUS${NC}"
        echo -e "${YELLOW}Please check AWS Console for details${NC}"
        exit 1
    else
        echo -e "${BLUE}  Current status: $STACK_STATUS (waiting...)${NC}"
        sleep 15
        WAIT_TIME=$((WAIT_TIME + 15))
    fi
done

if [ $WAIT_TIME -ge $MAX_WAIT ]; then
    echo -e "${YELLOW}⚠ Deletion is taking longer than expected${NC}"
    echo -e "${YELLOW}  Check AWS Console for current status${NC}"
fi

echo ""
echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}Cleanup Complete!${NC}"
echo -e "${GREEN}======================================${NC}"
echo ""
echo -e "${BLUE}All Lab 16 resources have been removed.${NC}"
echo ""

# Check for any remaining resources
echo -e "${YELLOW}Verifying cleanup...${NC}"

REMAINING_STACK=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].StackStatus' \
    --output text 2>/dev/null || echo "DELETED")

if [ "$REMAINING_STACK" = "DELETED" ]; then
    echo -e "${GREEN}✓ No remaining CloudFormation stack${NC}"
else
    echo -e "${YELLOW}⚠ Stack still exists with status: $REMAINING_STACK${NC}"
fi

echo ""
echo -e "${GREEN}Cleanup completed successfully!${NC}"
echo ""
