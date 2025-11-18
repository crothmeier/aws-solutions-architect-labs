#!/bin/bash
# Lab 08 Cleanup Script
set -e

YELLOW='\033[1;33m'
GREEN='\033[0;32m'
NC='\033[0m'

STACK_NAME="${STACK_NAME:-lab08-ecs-fargate}"
REGION="${AWS_REGION:-us-east-1}"

echo -e "${YELLOW}Lab 08: Cleanup${NC}\n"

read -p "Delete all resources? (yes/no) " -r
[[ ! $REPLY =~ ^[Yy][Ee][Ss]$ ]] && exit 0

# Scale service to 0
CLUSTER_NAME=$(aws cloudformation describe-stacks --stack-name $STACK_NAME --region $REGION \
  --query 'Stacks[0].Outputs[?OutputKey==`ClusterName`].OutputValue' --output text 2>/dev/null || true)
SERVICE_NAME=$(aws cloudformation describe-stacks --stack-name $STACK_NAME --region $REGION \
  --query 'Stacks[0].Outputs[?OutputKey==`ServiceName`].OutputValue' --output text 2>/dev/null || true)

if [ -n "$CLUSTER_NAME" ] && [ -n "$SERVICE_NAME" ]; then
    aws ecs update-service --cluster $CLUSTER_NAME --service $SERVICE_NAME --desired-count 0 --region $REGION 2>/dev/null || true
    sleep 10
fi

# Delete stack
aws cloudformation delete-stack --stack-name $STACK_NAME --region $REGION
aws cloudformation wait stack-delete-complete --stack-name $STACK_NAME --region $REGION

echo -e "${GREEN}✓ Cleanup complete${NC}"
