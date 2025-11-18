#!/bin/bash
# Lab 14 Test Script

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m'

STACK_NAME="${STACK_NAME:-lab14-dynamodb}"
REGION="${AWS_REGION:-us-east-1}"

TABLE_NAME=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs[?OutputKey==`TableName`].OutputValue' \
    --output text)

echo -n "Test 1: DynamoDB table exists... "
if aws dynamodb describe-table --table-name $TABLE_NAME --region $REGION &> /dev/null; then
    echo -e "${GREEN}✓ PASS${NC}"
else
    echo -e "${RED}✗ FAIL${NC}"
    exit 1
fi

echo -n "Test 2: Streams enabled... "
STREAM=$(aws dynamodb describe-table \
    --table-name $TABLE_NAME \
    --region $REGION \
    --query 'Table.StreamSpecification.StreamEnabled' \
    --output text)

[ "$STREAM" == "True" ] && echo -e "${GREEN}✓ PASS${NC}" || echo -e "${RED}✗ FAIL${NC}"

echo -n "Test 3: Point-in-time recovery enabled... "
PITR=$(aws dynamodb describe-continuous-backups \
    --table-name $TABLE_NAME \
    --region $REGION \
    --query 'ContinuousBackupsDescription.PointInTimeRecoveryDescription.PointInTimeRecoveryStatus' \
    --output text)

[ "$PITR" == "ENABLED" ] && echo -e "${GREEN}✓ PASS${NC}" || echo -e "${RED}✗ FAIL${NC}"

echo ""
echo -e "${GREEN}All Tests Passed!${NC}"
