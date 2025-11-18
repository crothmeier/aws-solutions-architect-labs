#!/bin/bash

# Lab 03 Deployment Script

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

STACK_NAME="${STACK_NAME:-lab03-vpc-peering-tgw}"
REGION="${AWS_REGION:-us-east-1}"
TEMPLATE_FILE="cloudformation/template.yaml"

echo -e "${GREEN}======================================"
echo "Lab 03: VPC Peering and Transit Gateway"
echo -e "======================================${NC}"

# Check AWS CLI
if ! command -v aws &> /dev/null; then
    echo -e "${RED}Error: AWS CLI not installed${NC}"
    exit 1
fi

# Check template
if [ ! -f "$TEMPLATE_FILE" ]; then
    echo -e "${RED}Error: Template not found${NC}"
    exit 1
fi

# Prompt for deployment type
echo ""
echo "Select deployment type:"
echo "1. VPC Peering only (cheaper, no transitive routing)"
echo "2. Transit Gateway only (expensive, transitive routing)"
echo "3. Both (for comparison)"
read -p "Enter choice [1-3]: " choice

case $choice in
    1) DEPLOY_TYPE="VPCPeering" ;;
    2) DEPLOY_TYPE="TransitGateway" ;;
    3) DEPLOY_TYPE="Both" ;;
    *) echo "Invalid choice"; exit 1 ;;
esac

echo -e "${GREEN}Deploying: $DEPLOY_TYPE${NC}"

# Cost warning for TGW
if [[ "$DEPLOY_TYPE" == "TransitGateway" || "$DEPLOY_TYPE" == "Both" ]]; then
    echo -e "${RED}======================================"
    echo "COST WARNING"
    echo "======================================"
    echo -e "Transit Gateway costs:"
    echo "- \$0.05/hour per attachment"
    echo "- 3 attachments = ~\$109/month"
    echo "- Plus \$0.02/GB data processing"
    echo ""
    echo -e "Delete immediately after lab!${NC}"
    echo -e "${RED}======================================${NC}"
    read -p "Continue? (yes/no) " -r
    if [[ ! $REPLY =~ ^[Yy][Ee][Ss]$ ]]; then
        exit 0
    fi
fi

# Validate template
echo -e "${YELLOW}Validating template...${NC}"
aws cloudformation validate-template \
    --template-body file://$TEMPLATE_FILE \
    --region $REGION > /dev/null
echo -e "${GREEN}✓ Validated${NC}"

# Create stack
echo -e "${YELLOW}Creating stack...${NC}"
aws cloudformation create-stack \
    --stack-name $STACK_NAME \
    --template-body file://$TEMPLATE_FILE \
    --region $REGION \
    --parameters \
        ParameterKey=EnvironmentName,ParameterValue=Lab03 \
        ParameterKey=DeploymentType,ParameterValue=$DEPLOY_TYPE

echo -e "${YELLOW}Waiting for completion (5-10 minutes)...${NC}"
aws cloudformation wait stack-create-complete \
    --stack-name $STACK_NAME \
    --region $REGION

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ Stack created${NC}"
else
    echo -e "${RED}✗ Stack failed${NC}"
    exit 1
fi

# Show outputs
echo ""
echo -e "${GREEN}======================================"
echo "Stack Outputs:"
echo -e "======================================${NC}"
aws cloudformation describe-stacks \
    --stack-name $STACK_NAME \
    --region $REGION \
    --query 'Stacks[0].Outputs[*].[OutputKey,OutputValue]' \
    --output table

echo ""
echo -e "${YELLOW}Run './scripts/test.sh' to validate connectivity${NC}"
echo -e "${YELLOW}Run './scripts/cleanup.sh' when done${NC}"
