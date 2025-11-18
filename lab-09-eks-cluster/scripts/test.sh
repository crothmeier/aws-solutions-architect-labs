#!/bin/bash
# Lab 09: EKS Testing Script
set -e

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${YELLOW}Lab 09: EKS Tests${NC}\n"

TESTS_PASSED=0
TESTS_FAILED=0

test_check() {
    if [ $1 -eq 0 ]; then
        echo -e "${GREEN}✓ $2${NC}"
        ((TESTS_PASSED++))
    else
        echo -e "${RED}✗ $2${NC}"
        ((TESTS_FAILED++))
    fi
}

# Test 1: kubectl configured
echo -e "${YELLOW}Test 1: kubectl configured${NC}"
if kubectl cluster-info &> /dev/null; then
    test_check 0 "kubectl connected to cluster"
else
    test_check 1 "kubectl not configured"
fi

# Test 2: Nodes ready
echo -e "${YELLOW}Test 2: Checking nodes${NC}"
READY_NODES=$(kubectl get nodes --no-headers 2>/dev/null | grep -c " Ready " || echo "0")
test_check $([ "$READY_NODES" -ge 2 ] && echo 0 || echo 1) "$READY_NODES nodes ready"

# Test 3: System pods running
echo -e "${YELLOW}Test 3: Checking system pods${NC}"
RUNNING_PODS=$(kubectl get pods -n kube-system --no-headers 2>/dev/null | grep -c " Running " || echo "0")
test_check $([ "$RUNNING_PODS" -ge 3 ] && echo 0 || echo 1) "$RUNNING_PODS system pods running"

# Test 4: Deploy sample app
echo -e "${YELLOW}Test 4: Deploying test app${NC}"
kubectl create deployment test-nginx --image=nginx:latest --replicas=2 &> /dev/null || true
sleep 5
TEST_PODS=$(kubectl get deployment test-nginx -o jsonpath='{.status.readyReplicas}' 2>/dev/null || echo "0")
test_check $([ "$TEST_PODS" -ge 1 ] && echo 0 || echo 1) "Test deployment running"

# Cleanup test deployment
kubectl delete deployment test-nginx &> /dev/null || true

echo ""
echo -e "${GREEN}Passed: $TESTS_PASSED${NC}"
echo -e "${RED}Failed: $TESTS_FAILED${NC}"
[ $TESTS_FAILED -eq 0 ] && exit 0 || exit 1
