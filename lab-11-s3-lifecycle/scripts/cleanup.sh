#!/bin/bash

# Lab 11 Cleanup Script
# Deletes all S3 buckets and CloudFormation stack

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
STACK_NAME="${STACK_NAME:-lab11-s3-lifecycle}"
REGION="${AWS_REGION:-us-east-1}"

echo -e "${YELLOW}======================================${NC}"
echo -e "${YELLOW}Lab 11: Cleanup${NC}"
echo -e "${YELLOW}======================================${NC}"
echo ""

# Check if stack exists
if ! aws cloudformation describe-stacks --stack-name $STACK_NAME --region $REGION &> /dev/null; then
    echo -e "${YELLOW}Stack $STACK_NAME does not exist. Nothing to clean up.${NC}"
    exit 0
fi

# Get bucket names
BUCKET_NAME=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs[?OutputKey==`MainBucketName`].OutputValue' \
    --output text 2>/dev/null || echo "")

ARCHIVE_BUCKET=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs[?OutputKey==`ArchiveBucketName`].OutputValue' \
    --output text 2>/dev/null || echo "")

INTELLIGENT_BUCKET=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs[?OutputKey==`IntelligentTieringBucketName`].OutputValue' \
    --output text 2>/dev/null || echo "")

echo -e "${YELLOW}This will delete the following resources:${NC}"
echo -e "  - S3 Buckets:"
[ -n "$BUCKET_NAME" ] && echo -e "    * $BUCKET_NAME"
[ -n "$ARCHIVE_BUCKET" ] && echo -e "    * $ARCHIVE_BUCKET"
[ -n "$INTELLIGENT_BUCKET" ] && echo -e "    * $INTELLIGENT_BUCKET"
echo -e "  - KMS Keys"
echo -e "  - IAM Roles and Policies"
echo -e "  - CloudFormation Stack: $STACK_NAME"
echo ""
read -p "Are you sure you want to continue? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo -e "${YELLOW}Cleanup cancelled${NC}"
    exit 0
fi

# Function to empty and delete bucket
empty_and_delete_bucket() {
    local bucket=$1

    if [ -z "$bucket" ]; then
        return
    fi

    echo -e "${YELLOW}Emptying bucket: $bucket${NC}"

    # Delete all object versions
    echo -n "  Deleting object versions... "
    aws s3api list-object-versions \
        --bucket $bucket \
        --region $REGION \
        --output json \
        --query 'Versions[].{Key:Key,VersionId:VersionId}' 2>/dev/null | \
    jq -r '.[] | "\(.Key)\t\(.VersionId)"' | \
    while IFS=$'\t' read -r key versionId; do
        if [ -n "$key" ] && [ -n "$versionId" ]; then
            aws s3api delete-object \
                --bucket $bucket \
                --key "$key" \
                --version-id "$versionId" \
                --region $REGION &> /dev/null || true
        fi
    done
    echo -e "${GREEN}Done${NC}"

    # Delete all delete markers
    echo -n "  Deleting delete markers... "
    aws s3api list-object-versions \
        --bucket $bucket \
        --region $REGION \
        --output json \
        --query 'DeleteMarkers[].{Key:Key,VersionId:VersionId}' 2>/dev/null | \
    jq -r '.[] | "\(.Key)\t\(.VersionId)"' | \
    while IFS=$'\t' read -r key versionId; do
        if [ -n "$key" ] && [ -n "$versionId" ]; then
            aws s3api delete-object \
                --bucket $bucket \
                --key "$key" \
                --version-id "$versionId" \
                --region $REGION &> /dev/null || true
        fi
    done
    echo -e "${GREEN}Done${NC}"

    # Alternative: use S3 sync to empty bucket
    echo -n "  Final cleanup... "
    aws s3 rm s3://$bucket --recursive --region $REGION &> /dev/null || true
    echo -e "${GREEN}Done${NC}"
}

# Empty all buckets
if [ -n "$BUCKET_NAME" ]; then
    empty_and_delete_bucket $BUCKET_NAME
fi

if [ -n "$ARCHIVE_BUCKET" ]; then
    # Disable Object Lock before deleting
    echo -e "${YELLOW}Note: Archive bucket has Object Lock. Some objects may require governance bypass.${NC}"
    empty_and_delete_bucket $ARCHIVE_BUCKET
fi

if [ -n "$INTELLIGENT_BUCKET" ]; then
    empty_and_delete_bucket $INTELLIGENT_BUCKET
fi

# Delete CloudFormation stack
echo ""
echo -e "${YELLOW}Deleting CloudFormation stack: $STACK_NAME${NC}"
aws cloudformation delete-stack \
    --stack-name $STACK_NAME \
    --region $REGION

echo -e "${YELLOW}Waiting for stack deletion to complete...${NC}"
echo -e "${YELLOW}This may take 2-3 minutes...${NC}"

aws cloudformation wait stack-delete-complete \
    --stack-name $STACK_NAME \
    --region $REGION

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ Stack deleted successfully${NC}"
else
    echo -e "${RED}✗ Stack deletion failed${NC}"
    echo -e "${YELLOW}You may need to manually delete remaining resources${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}Cleanup Complete!${NC}"
echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}All resources have been deleted.${NC}"
