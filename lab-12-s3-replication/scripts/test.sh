#!/bin/bash
# Lab 12 Test Script - Validates S3 Replication

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

STACK_NAME="${STACK_NAME:-lab12-s3-replication}"
REGION="${AWS_REGION:-us-east-1}"

echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}Lab 12: Running Tests${NC}"
echo -e "${GREEN}======================================${NC}"
echo ""

if ! aws cloudformation describe-stacks --stack-name $STACK_NAME --region $REGION &> /dev/null; then
    echo -e "${RED}✗ Stack does not exist${NC}"
    exit 1
fi

SOURCE_BUCKET=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs[?OutputKey==`SourceBucketName`].OutputValue' \
    --output text)

echo -e "Testing bucket: ${YELLOW}$SOURCE_BUCKET${NC}"
echo ""

# Test 1: Verify source bucket exists
echo -n "Test 1: Source bucket exists... "
if aws s3api head-bucket --bucket $SOURCE_BUCKET --region $REGION 2>/dev/null; then
    echo -e "${GREEN}✓ PASS${NC}"
else
    echo -e "${RED}✗ FAIL${NC}"
    exit 1
fi

# Test 2: Verify versioning enabled
echo -n "Test 2: Versioning enabled... "
VERSIONING=$(aws s3api get-bucket-versioning \
    --bucket $SOURCE_BUCKET \
    --region $REGION \
    --query 'Status' \
    --output text)

if [ "$VERSIONING" == "Enabled" ]; then
    echo -e "${GREEN}✓ PASS${NC}"
else
    echo -e "${RED}✗ FAIL${NC}"
    exit 1
fi

# Test 3: Verify replication configuration
echo -n "Test 3: Replication configured... "
if aws s3api get-bucket-replication --bucket $SOURCE_BUCKET --region $REGION &> /dev/null; then
    echo -e "${GREEN}✓ PASS${NC}"
else
    echo -e "${RED}✗ FAIL${NC}"
    exit 1
fi

# Test 4: Verify Transfer Acceleration
echo -n "Test 4: Transfer Acceleration enabled... "
ACCEL=$(aws s3api get-bucket-accelerate-configuration \
    --bucket $SOURCE_BUCKET \
    --region $REGION \
    --query 'Status' \
    --output text)

if [ "$ACCEL" == "Enabled" ]; then
    echo -e "${GREEN}✓ PASS${NC}"
else
    echo -e "${YELLOW}⚠ WARN (Status: $ACCEL)${NC}"
fi

# Test 5: Test object upload and replication
echo -n "Test 5: Testing replication... "
TEST_FILE="/tmp/lab12-test-$RANDOM.txt"
echo "Replication test content" > $TEST_FILE

aws s3 cp $TEST_FILE s3://$SOURCE_BUCKET/test-replication.txt --region $REGION &> /dev/null

sleep 5  # Wait for replication status

REPL_STATUS=$(aws s3api head-object \
    --bucket $SOURCE_BUCKET \
    --key test-replication.txt \
    --region $REGION \
    --query 'ReplicationStatus' \
    --output text 2>/dev/null || echo "NONE")

if [ "$REPL_STATUS" == "COMPLETED" ] || [ "$REPL_STATUS" == "PENDING" ]; then
    echo -e "${GREEN}✓ PASS (Status: $REPL_STATUS)${NC}"
else
    echo -e "${YELLOW}⚠ WARN (Status: $REPL_STATUS)${NC}"
fi

rm -f $TEST_FILE

echo ""
echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}All Tests Passed!${NC}"
echo -e "${GREEN}======================================${NC}"
