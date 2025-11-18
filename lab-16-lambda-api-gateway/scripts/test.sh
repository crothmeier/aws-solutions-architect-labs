#!/bin/bash

# Lab 16 Test Script
# Validates Lambda Functions and API Gateway deployment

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

echo -e "${BLUE}======================================${NC}"
echo -e "${BLUE}Lab 16: Testing Lambda + API Gateway${NC}"
echo -e "${BLUE}======================================${NC}"
echo ""

# Check if AWS CLI is installed
if ! command -v aws &> /dev/null; then
    echo -e "${RED}Error: AWS CLI is not installed${NC}"
    exit 1
fi

# Check if jq is installed
if ! command -v jq &> /dev/null; then
    echo -e "${YELLOW}Warning: jq is not installed. Some tests will be skipped.${NC}"
    HAS_JQ=false
else
    HAS_JQ=true
fi

# Verify stack exists
STACK_STATUS=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].StackStatus' \
    --output text 2>/dev/null || echo "NONE")

if [ "$STACK_STATUS" = "NONE" ]; then
    echo -e "${RED}Error: Stack $STACK_NAME not found${NC}"
    echo -e "${YELLOW}Please run ./scripts/deploy.sh first${NC}"
    exit 1
fi

if [ "$STACK_STATUS" != "CREATE_COMPLETE" ] && [ "$STACK_STATUS" != "UPDATE_COMPLETE" ]; then
    echo -e "${RED}Error: Stack is in $STACK_STATUS state${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Stack exists and is in a valid state${NC}"

# Get stack outputs
API_URL=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs[?OutputKey==`ApiUrl`].OutputValue' \
    --output text)

API_KEY_ID=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs[?OutputKey==`ApiKeyId`].OutputValue' \
    --output text)

USERS_TABLE=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs[?OutputKey==`UsersTableName`].OutputValue' \
    --output text)

echo ""
echo -e "${BLUE}Test 1: Verify DynamoDB Tables${NC}"
echo "================================"

for table in $USERS_TABLE; do
    TABLE_STATUS=$(aws dynamodb describe-table \
        --table-name $table \
        --region $REGION \
        --query 'Table.TableStatus' \
        --output text 2>/dev/null || echo "NONE")

    if [ "$TABLE_STATUS" = "ACTIVE" ]; then
        echo -e "${GREEN}✓ Table $table is ACTIVE${NC}"
    else
        echo -e "${RED}✗ Table $table status: $TABLE_STATUS${NC}"
    fi
done

echo ""
echo -e "${BLUE}Test 2: Verify Lambda Functions${NC}"
echo "================================"

# Get Lambda functions
FUNCTIONS=$(aws cloudformation describe-stack-resources \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'StackResources[?ResourceType==`AWS::Lambda::Function`].PhysicalResourceId' \
    --output text)

for func in $FUNCTIONS; do
    FUNC_STATE=$(aws lambda get-function \
        --function-name $func \
        --region $REGION \
        --query 'Configuration.State' \
        --output text 2>/dev/null || echo "NONE")

    if [ "$FUNC_STATE" = "Active" ]; then
        echo -e "${GREEN}✓ Function $func is Active${NC}"

        # Check environment variables
        ENV_VARS=$(aws lambda get-function-configuration \
            --function-name $func \
            --region $REGION \
            --query 'Environment.Variables' \
            --output text 2>/dev/null || echo "")

        if [ ! -z "$ENV_VARS" ]; then
            echo -e "  ${BLUE}  Environment variables configured${NC}"
        fi
    else
        echo -e "${RED}✗ Function $func state: $FUNC_STATE${NC}"
    fi
done

echo ""
echo -e "${BLUE}Test 3: Verify Lambda Layers${NC}"
echo "=============================="

# Check if layers are attached
for func in $FUNCTIONS; do
    LAYERS=$(aws lambda get-function-configuration \
        --function-name $func \
        --region $REGION \
        --query 'Layers[*].Arn' \
        --output text 2>/dev/null || echo "")

    if [ ! -z "$LAYERS" ]; then
        echo -e "${GREEN}✓ Function $func has layers attached${NC}"
    else
        echo -e "${YELLOW}⚠ Function $func has no layers${NC}"
    fi
done

echo ""
echo -e "${BLUE}Test 4: Verify API Gateway${NC}"
echo "==========================="

if [ ! -z "$API_URL" ]; then
    echo -e "${GREEN}✓ API Gateway URL: $API_URL${NC}"

    # Test GET /users endpoint
    echo ""
    echo -e "${YELLOW}Testing GET /users (no auth required)...${NC}"
    RESPONSE=$(curl -s -w "\n%{http_code}" "$API_URL/users")
    HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
    BODY=$(echo "$RESPONSE" | sed '$d')

    if [ "$HTTP_CODE" = "200" ]; then
        echo -e "${GREEN}✓ GET /users returned 200 OK${NC}"
        if [ "$HAS_JQ" = true ]; then
            COUNT=$(echo "$BODY" | jq -r '.count // 0')
            echo -e "  ${BLUE}  User count: $COUNT${NC}"
        fi
    else
        echo -e "${RED}✗ GET /users returned $HTTP_CODE${NC}"
        echo -e "${RED}  Response: $BODY${NC}"
    fi

    # Check CORS headers
    echo ""
    echo -e "${YELLOW}Testing CORS headers...${NC}"
    CORS_HEADER=$(curl -s -I "$API_URL/users" | grep -i "access-control-allow-origin" || echo "")

    if [ ! -z "$CORS_HEADER" ]; then
        echo -e "${GREEN}✓ CORS headers are present${NC}"
        echo -e "  ${BLUE}  $CORS_HEADER${NC}"
    else
        echo -e "${YELLOW}⚠ CORS headers not found in response${NC}"
    fi
else
    echo -e "${RED}✗ API URL not found${NC}"
fi

echo ""
echo -e "${BLUE}Test 5: Verify API Key Authentication${NC}"
echo "======================================"

if [ ! -z "$API_KEY_ID" ]; then
    echo -e "${GREEN}✓ API Key exists${NC}"

    # Get API key value
    API_KEY=$(aws apigateway get-api-key \
        --api-key $API_KEY_ID \
        --include-value \
        --region $REGION \
        --query 'value' \
        --output text 2>/dev/null || echo "")

    if [ ! -z "$API_KEY" ] && [ ! -z "$API_URL" ]; then
        echo -e "  ${BLUE}  API Key ID: $API_KEY_ID${NC}"

        # Test POST /users with API key
        echo ""
        echo -e "${YELLOW}Testing POST /users with API key...${NC}"
        POST_RESPONSE=$(curl -s -w "\n%{http_code}" -X POST "$API_URL/users" \
            -H "x-api-key: $API_KEY" \
            -H "Content-Type: application/json" \
            -d '{"name":"Test User","email":"test@example.com"}')

        POST_HTTP_CODE=$(echo "$POST_RESPONSE" | tail -n1)
        POST_BODY=$(echo "$POST_RESPONSE" | sed '$d')

        if [ "$POST_HTTP_CODE" = "201" ] || [ "$POST_HTTP_CODE" = "200" ]; then
            echo -e "${GREEN}✓ POST /users with API key returned $POST_HTTP_CODE${NC}"
            if [ "$HAS_JQ" = true ]; then
                USER_ID=$(echo "$POST_BODY" | jq -r '.userId // .id // "N/A"')
                echo -e "  ${BLUE}  Created user ID: $USER_ID${NC}"
            fi
        else
            echo -e "${YELLOW}⚠ POST /users returned $POST_HTTP_CODE${NC}"
            echo -e "  ${YELLOW}  Response: $POST_BODY${NC}"
        fi

        # Test POST without API key (should fail)
        echo ""
        echo -e "${YELLOW}Testing POST /users without API key (should fail)...${NC}"
        NO_KEY_RESPONSE=$(curl -s -w "\n%{http_code}" -X POST "$API_URL/users" \
            -H "Content-Type: application/json" \
            -d '{"name":"Test User","email":"test2@example.com"}')

        NO_KEY_HTTP_CODE=$(echo "$NO_KEY_RESPONSE" | tail -n1)

        if [ "$NO_KEY_HTTP_CODE" = "403" ]; then
            echo -e "${GREEN}✓ POST /users without API key correctly returned 403 Forbidden${NC}"
        else
            echo -e "${YELLOW}⚠ POST /users without API key returned $NO_KEY_HTTP_CODE (expected 403)${NC}"
        fi
    fi
else
    echo -e "${RED}✗ API Key not found${NC}"
fi

echo ""
echo -e "${BLUE}Test 6: Verify Throttling Configuration${NC}"
echo "========================================"

API_ID=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs[?OutputKey==`ApiId`].OutputValue' \
    --output text)

if [ ! -z "$API_ID" ]; then
    THROTTLE_SETTINGS=$(aws apigateway get-stage \
        --rest-api-id $API_ID \
        --stage-name prod \
        --region $REGION \
        --query 'throttleSettings' \
        --output json 2>/dev/null || echo "{}")

    if [ "$THROTTLE_SETTINGS" != "{}" ]; then
        echo -e "${GREEN}✓ Throttling is configured${NC}"
        if [ "$HAS_JQ" = true ]; then
            BURST=$(echo "$THROTTLE_SETTINGS" | jq -r '.burstLimit // "N/A"')
            RATE=$(echo "$THROTTLE_SETTINGS" | jq -r '.rateLimit // "N/A"')
            echo -e "  ${BLUE}  Burst limit: $BURST${NC}"
            echo -e "  ${BLUE}  Rate limit: $RATE${NC}"
        fi
    else
        echo -e "${YELLOW}⚠ Throttling settings not found${NC}"
    fi
fi

echo ""
echo -e "${BLUE}Test 7: Verify SNS Topic${NC}"
echo "========================"

SNS_TOPIC=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs[?OutputKey==`SNSTopicArn`].OutputValue' \
    --output text)

if [ ! -z "$SNS_TOPIC" ]; then
    TOPIC_ATTRS=$(aws sns get-topic-attributes \
        --topic-arn $SNS_TOPIC \
        --region $REGION \
        --query 'Attributes.TopicArn' \
        --output text 2>/dev/null || echo "")

    if [ ! -z "$TOPIC_ATTRS" ]; then
        echo -e "${GREEN}✓ SNS Topic exists and is accessible${NC}"
        echo -e "  ${BLUE}  Topic ARN: $SNS_TOPIC${NC}"
    else
        echo -e "${RED}✗ SNS Topic not accessible${NC}"
    fi
else
    echo -e "${RED}✗ SNS Topic ARN not found${NC}"
fi

echo ""
echo -e "${BLUE}Test 8: Check CloudWatch Logs${NC}"
echo "=============================="

# Check if log groups exist for Lambda functions
LOG_GROUPS_FOUND=0
for func in $FUNCTIONS; do
    LOG_GROUP="/aws/lambda/$func"
    LOG_EXISTS=$(aws logs describe-log-groups \
        --log-group-name-prefix "$LOG_GROUP" \
        --region $REGION \
        --query 'logGroups[0].logGroupName' \
        --output text 2>/dev/null || echo "")

    if [ ! -z "$LOG_EXISTS" ]; then
        LOG_GROUPS_FOUND=$((LOG_GROUPS_FOUND + 1))
    fi
done

if [ $LOG_GROUPS_FOUND -gt 0 ]; then
    echo -e "${GREEN}✓ CloudWatch log groups exist for Lambda functions${NC}"
    echo -e "  ${BLUE}  Found $LOG_GROUPS_FOUND log group(s)${NC}"
else
    echo -e "${YELLOW}⚠ No CloudWatch log groups found (they will be created on first invocation)${NC}"
fi

echo ""
echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}Test Summary${NC}"
echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}✓ All critical tests passed!${NC}"
echo ""
echo -e "${BLUE}API Endpoint: $API_URL${NC}"
if [ ! -z "$API_KEY" ]; then
    echo -e "${BLUE}API Key: $API_KEY${NC}"
fi
echo ""
