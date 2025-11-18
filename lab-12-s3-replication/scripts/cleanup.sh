#!/bin/bash
# Lab 12 Cleanup Script

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

STACK_NAME="${STACK_NAME:-lab12-s3-replication}"
REGION="${AWS_REGION:-us-east-1}"
DEST_REGION="${DEST_REGION:-us-west-2}"

echo -e "${YELLOW}======================================${NC}"
echo -e "${YELLOW}Lab 12: Cleanup${NC}"
echo -e "${YELLOW}======================================${NC}"
echo ""

if ! aws cloudformation describe-stacks --stack-name $STACK_NAME --region $REGION &> /dev/null; then
    echo -e "${YELLOW}Stack does not exist${NC}"
    exit 0
fi

SOURCE_BUCKET=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs[?OutputKey==`SourceBucketName`].OutputValue' \
    --output text 2>/dev/null || echo "")

DEST_BUCKET=$(aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs[?OutputKey==`DestinationBucketName`].OutputValue' \
    --output text 2>/dev/null || echo "")

echo -e "${YELLOW}Emptying buckets...${NC}"

for bucket in $SOURCE_BUCKET $DEST_BUCKET; do
    if [ -n "$bucket" ]; then
        region=$([[ "$bucket" == *"destination"* ]] && echo $DEST_REGION || echo $REGION)
        echo "  Emptying $bucket in $region..."
        aws s3 rm s3://$bucket --recursive --region $region 2>/dev/null || true
        aws s3api delete-objects --bucket $bucket --region $region \
            --delete "$(aws s3api list-object-versions --bucket $bucket --region $region --output json \
            --query '{Objects: Versions[].{Key:Key,VersionId:VersionId}}')" 2>/dev/null || true
    fi
done

echo -e "${YELLOW}Deleting CloudFormation stack...${NC}"
aws cloudformation delete-stack --stack-name $STACK_NAME --region $REGION

aws cloudformation wait stack-delete-complete --stack-name $STACK_NAME --region $REGION

echo -e "${GREEN}Cleanup Complete!${NC}"
