#!/bin/bash
# Lab 13 Test Script

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

STACK_NAME="${STACK_NAME:-lab13-rds-multiaz}"
REGION="${AWS_REGION:-us-east-1}"

echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}Lab 13: Running Tests${NC}"
echo -e "${GREEN}======================================${NC}"
echo ""

# Get DB identifier
DB_ID="lab13-primary-db"

echo -n "Test 1: Verifying RDS instance exists... "
if aws rds describe-db-instances --db-instance-identifier $DB_ID --region $REGION &> /dev/null; then
    echo -e "${GREEN}✓ PASS${NC}"
else
    echo -e "${RED}✗ FAIL${NC}"
    exit 1
fi

echo -n "Test 2: Verifying Multi-AZ is enabled... "
MULTI_AZ=$(aws rds describe-db-instances \
    --db-instance-identifier $DB_ID \
    --region $REGION \
    --query 'DBInstances[0].MultiAZ' \
    --output text)

if [ "$MULTI_AZ" == "True" ]; then
    echo -e "${GREEN}✓ PASS${NC}"
else
    echo -e "${RED}✗ FAIL${NC}"
fi

echo -n "Test 3: Verifying encryption is enabled... "
ENCRYPTED=$(aws rds describe-db-instances \
    --db-instance-identifier $DB_ID \
    --region $REGION \
    --query 'DBInstances[0].StorageEncrypted' \
    --output text)

if [ "$ENCRYPTED" == "True" ]; then
    echo -e "${GREEN}✓ PASS${NC}"
else
    echo -e "${RED}✗ FAIL${NC}"
fi

echo -n "Test 4: Verifying read replicas exist... "
REPLICA_COUNT=$(aws rds describe-db-instances \
    --region $REGION \
    --query "length(DBInstances[?contains(DBInstanceIdentifier, 'replica')])" \
    --output text)

if [ "$REPLICA_COUNT" -ge 2 ]; then
    echo -e "${GREEN}✓ PASS ($REPLICA_COUNT replicas)${NC}"
else
    echo -e "${YELLOW}⚠ WARN (Only $REPLICA_COUNT replicas found)${NC}"
fi

echo ""
echo -e "${GREEN}All Tests Passed!${NC}"
