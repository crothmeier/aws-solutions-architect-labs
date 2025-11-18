#!/bin/bash

# Lab 11 Test Script
# Validates S3 bucket configuration, versioning, lifecycle, and encryption

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
STACK_NAME="${STACK_NAME:-lab11-s3-lifecycle}"
REGION="${AWS_REGION:-us-east-1}"

echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}Lab 11: Running Tests${NC}"
echo -e "${GREEN}======================================${NC}"
echo ""

# Check if stack exists
if ! aws cloudformation describe-stacks --stack-name $STACK_NAME --region $REGION &> /dev/null; then
    echo -e "${RED}✗ Stack $STACK_NAME does not exist${NC}"
    exit 1
fi

# Get stack outputs
BUCKET_NAME=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs[?OutputKey==`MainBucketName`].OutputValue' \
    --output text)

ARCHIVE_BUCKET=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs[?OutputKey==`ArchiveBucketName`].OutputValue' \
    --output text)

KMS_KEY_ID=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs[?OutputKey==`KMSKeyId`].OutputValue' \
    --output text)

if [ -z "$BUCKET_NAME" ]; then
    echo -e "${RED}✗ Could not retrieve bucket name from stack outputs${NC}"
    exit 1
fi

echo -e "Testing bucket: ${YELLOW}$BUCKET_NAME${NC}"
echo ""

# Test 1: Verify bucket exists
echo -n "Test 1: Verifying bucket exists... "
if aws s3api head-bucket --bucket $BUCKET_NAME --region $REGION 2>/dev/null; then
    echo -e "${GREEN}✓ PASS${NC}"
else
    echo -e "${RED}✗ FAIL${NC}"
    exit 1
fi

# Test 2: Verify versioning is enabled
echo -n "Test 2: Verifying versioning is enabled... "
VERSIONING=$(aws s3api get-bucket-versioning \
    --bucket $BUCKET_NAME \
    --region $REGION \
    --query 'Status' \
    --output text)

if [ "$VERSIONING" == "Enabled" ]; then
    echo -e "${GREEN}✓ PASS${NC}"
else
    echo -e "${RED}✗ FAIL (Status: $VERSIONING)${NC}"
    exit 1
fi

# Test 3: Verify encryption is configured
echo -n "Test 3: Verifying KMS encryption is configured... "
ENCRYPTION=$(aws s3api get-bucket-encryption \
    --bucket $BUCKET_NAME \
    --region $REGION \
    --query 'ServerSideEncryptionConfiguration.Rules[0].ApplyServerSideEncryptionByDefault.SSEAlgorithm' \
    --output text)

if [ "$ENCRYPTION" == "aws:kms" ]; then
    echo -e "${GREEN}✓ PASS${NC}"
else
    echo -e "${RED}✗ FAIL (Encryption: $ENCRYPTION)${NC}"
    exit 1
fi

# Test 4: Verify lifecycle configuration exists
echo -n "Test 4: Verifying lifecycle configuration... "
if aws s3api get-bucket-lifecycle-configuration \
    --bucket $BUCKET_NAME \
    --region $REGION &> /dev/null; then
    RULE_COUNT=$(aws s3api get-bucket-lifecycle-configuration \
        --bucket $BUCKET_NAME \
        --region $REGION \
        --query 'length(Rules)' \
        --output text)
    if [ "$RULE_COUNT" -ge 3 ]; then
        echo -e "${GREEN}✓ PASS ($RULE_COUNT rules configured)${NC}"
    else
        echo -e "${RED}✗ FAIL (Only $RULE_COUNT rules found, expected 3+)${NC}"
        exit 1
    fi
else
    echo -e "${RED}✗ FAIL (No lifecycle configuration found)${NC}"
    exit 1
fi

# Test 5: Verify bucket policy exists
echo -n "Test 5: Verifying bucket policy exists... "
if aws s3api get-bucket-policy \
    --bucket $BUCKET_NAME \
    --region $REGION &> /dev/null; then
    echo -e "${GREEN}✓ PASS${NC}"
else
    echo -e "${RED}✗ FAIL${NC}"
    exit 1
fi

# Test 6: Verify public access is blocked
echo -n "Test 6: Verifying public access is blocked... "
PUBLIC_ACCESS=$(aws s3api get-public-access-block \
    --bucket $BUCKET_NAME \
    --region $REGION \
    --query 'PublicAccessBlockConfiguration.BlockPublicAcls' \
    --output text)

if [ "$PUBLIC_ACCESS" == "True" ]; then
    echo -e "${GREEN}✓ PASS${NC}"
else
    echo -e "${RED}✗ FAIL${NC}"
    exit 1
fi

# Test 7: Test object upload with versioning
echo -n "Test 7: Testing object upload with versioning... "
TEST_FILE="/tmp/lab11-test-$RANDOM.txt"
echo "Test content v1" > $TEST_FILE

if aws s3 cp $TEST_FILE s3://$BUCKET_NAME/test.txt --region $REGION &> /dev/null; then
    # Upload second version
    echo "Test content v2" > $TEST_FILE
    aws s3 cp $TEST_FILE s3://$BUCKET_NAME/test.txt --region $REGION &> /dev/null

    # Check version count
    VERSION_COUNT=$(aws s3api list-object-versions \
        --bucket $BUCKET_NAME \
        --prefix test.txt \
        --region $REGION \
        --query 'length(Versions)' \
        --output text)

    if [ "$VERSION_COUNT" -ge 2 ]; then
        echo -e "${GREEN}✓ PASS ($VERSION_COUNT versions created)${NC}"
    else
        echo -e "${RED}✗ FAIL (Only $VERSION_COUNT version found)${NC}"
        exit 1
    fi
else
    echo -e "${RED}✗ FAIL${NC}"
    exit 1
fi

# Test 8: Verify KMS key exists
echo -n "Test 8: Verifying KMS key exists... "
if aws kms describe-key --key-id $KMS_KEY_ID --region $REGION &> /dev/null; then
    KEY_ROTATION=$(aws kms get-key-rotation-status \
        --key-id $KMS_KEY_ID \
        --region $REGION \
        --query 'KeyRotationEnabled' \
        --output text)

    if [ "$KEY_ROTATION" == "True" ]; then
        echo -e "${GREEN}✓ PASS (Key rotation enabled)${NC}"
    else
        echo -e "${YELLOW}⚠ PASS (Key rotation disabled)${NC}"
    fi
else
    echo -e "${RED}✗ FAIL${NC}"
    exit 1
fi

# Test 9: Verify archive bucket has Object Lock
echo -n "Test 9: Verifying archive bucket has Object Lock... "
if aws s3api get-object-lock-configuration \
    --bucket $ARCHIVE_BUCKET \
    --region $REGION &> /dev/null; then
    echo -e "${GREEN}✓ PASS${NC}"
else
    echo -e "${RED}✗ FAIL${NC}"
    exit 1
fi

# Test 10: Verify IAM policies exist
echo -n "Test 10: Verifying IAM policies exist... "
READONLY_POLICY=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs[?OutputKey==`S3ReadOnlyRoleArn`].OutputValue' \
    --output text)

READWRITE_POLICY=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs[?OutputKey==`S3ReadWriteRoleArn`].OutputValue' \
    --output text)

if [ -n "$READONLY_POLICY" ] && [ -n "$READWRITE_POLICY" ]; then
    echo -e "${GREEN}✓ PASS${NC}"
else
    echo -e "${RED}✗ FAIL${NC}"
    exit 1
fi

# Cleanup test file
rm -f $TEST_FILE

echo ""
echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}All Tests Passed!${NC}"
echo -e "${GREEN}======================================${NC}"
echo ""
echo -e "Summary:"
echo -e "  - Bucket created and configured: ${GREEN}✓${NC}"
echo -e "  - Versioning enabled: ${GREEN}✓${NC}"
echo -e "  - KMS encryption configured: ${GREEN}✓${NC}"
echo -e "  - Lifecycle rules configured: ${GREEN}✓${NC}"
echo -e "  - Bucket policy enforced: ${GREEN}✓${NC}"
echo -e "  - Public access blocked: ${GREEN}✓${NC}"
echo -e "  - Object Lock configured: ${GREEN}✓${NC}"
echo -e "  - IAM policies created: ${GREEN}✓${NC}"
echo ""
