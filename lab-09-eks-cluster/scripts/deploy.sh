#!/bin/bash
# Lab 09: EKS Cluster Deployment
set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}Lab 09: EKS Cluster Deployment${NC}\n"

# Using eksctl (fastest method)
if command -v eksctl &> /dev/null; then
    echo -e "${YELLOW}Creating EKS cluster with eksctl...${NC}"
    eksctl create cluster \
      --name lab09-eks-cluster \
      --region us-east-1 \
      --nodegroup-name standard-workers \
      --node-type t3.medium \
      --nodes 2 \
      --nodes-min 2 \
      --nodes-max 6 \
      --managed

    echo -e "${GREEN}✓ Cluster created${NC}"
    echo -e "${YELLOW}Configuring kubectl...${NC}"
    aws eks update-kubeconfig --name lab09-eks-cluster --region us-east-1

    echo -e "${GREEN}✓ kubectl configured${NC}"
    kubectl get nodes
else
    echo -e "${YELLOW}eksctl not found. Using CloudFormation...${NC}"
    aws cloudformation create-stack \
      --stack-name lab09-eks-cluster \
      --template-body file://cloudformation/template.yaml \
      --capabilities CAPABILITY_IAM \
      --region us-east-1

    echo -e "${YELLOW}Waiting for stack creation (15-20 min)...${NC}"
    aws cloudformation wait stack-create-complete \
      --stack-name lab09-eks-cluster --region us-east-1

    echo -e "${GREEN}✓ Stack created${NC}"
    aws eks update-kubeconfig --name lab09-eks-cluster --region us-east-1
fi

echo -e "\n${GREEN}Deployment complete!${NC}"
echo "Run: kubectl get nodes"
