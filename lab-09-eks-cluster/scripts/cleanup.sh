#!/bin/bash
# Lab 09: EKS Cleanup
set -e

YELLOW='\033[1;33m'
GREEN='\033[0;32m'
NC='\033[0m'

echo -e "${YELLOW}Lab 09: EKS Cleanup${NC}\n"

read -p "Delete EKS cluster? (yes/no) " -r
[[ ! $REPLY =~ ^[Yy][Ee][Ss]$ ]] && exit 0

# Delete all Kubernetes resources
kubectl delete all --all --all-namespaces 2>/dev/null || true

# Delete cluster
if command -v eksctl &> /dev/null; then
    eksctl delete cluster --name lab09-eks-cluster --region us-east-1
else
    aws cloudformation delete-stack --stack-name lab09-eks-cluster --region us-east-1
    aws cloudformation wait stack-delete-complete --stack-name lab09-eks-cluster --region us-east-1
fi

echo -e "${GREEN}✓ Cleanup complete${NC}"
