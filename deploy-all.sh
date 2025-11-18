#!/bin/bash

# Deploy All Labs Script
# Deploys one or more labs to AWS using CloudFormation

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Default configuration
REGION="${AWS_REGION:-us-east-1}"
DEPLOY_METHOD="${DEPLOY_METHOD:-cloudformation}"
LABS=""

# Usage function
usage() {
    echo -e "${GREEN}AWS SAA Labs - Deploy All Script${NC}"
    echo ""
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  -r, --region REGION       AWS region (default: us-east-1)"
    echo "  -l, --labs LABS           Comma-separated lab numbers (e.g., 1,2,3 or 1-5)"
    echo "  -m, --method METHOD       Deployment method: cloudformation or terraform (default: cloudformation)"
    echo "  -h, --help                Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0 --labs 1,2,3           # Deploy labs 1, 2, and 3"
    echo "  $0 --labs 1-5             # Deploy labs 1 through 5"
    echo "  $0 --labs all             # Deploy all 25 labs (WARNING: EXPENSIVE!)"
    echo "  $0 --region us-west-2 --labs 1,2  # Deploy to specific region"
    echo ""
    exit 1
}

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -r|--region)
            REGION="$2"
            shift 2
            ;;
        -l|--labs)
            LABS="$2"
            shift 2
            ;;
        -m|--method)
            DEPLOY_METHOD="$2"
            shift 2
            ;;
        -h|--help)
            usage
            ;;
        *)
            echo -e "${RED}Unknown option: $1${NC}"
            usage
            ;;
    esac
done

# Check if labs parameter is provided
if [ -z "$LABS" ]; then
    echo -e "${RED}Error: --labs parameter is required${NC}"
    usage
fi

# Function to expand lab ranges
expand_labs() {
    local input="$1"
    local result=""

    if [ "$input" == "all" ]; then
        result=$(seq 1 25 | tr '\n' ' ')
    else
        # Split by comma
        IFS=',' read -ra PARTS <<< "$input"
        for part in "${PARTS[@]}"; do
            if [[ $part =~ ^([0-9]+)-([0-9]+)$ ]]; then
                # Range (e.g., 1-5)
                start=${BASH_REMATCH[1]}
                end=${BASH_REMATCH[2]}
                result="$result $(seq $start $end | tr '\n' ' ')"
            else
                # Single number
                result="$result $part"
            fi
        done
    fi

    echo "$result" | xargs
}

# Expand lab numbers
LAB_NUMBERS=$(expand_labs "$LABS")

# Convert to array
LAB_ARRAY=($LAB_NUMBERS)
TOTAL_LABS=${#LAB_ARRAY[@]}

echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}AWS SAA Labs - Deployment${NC}"
echo -e "${GREEN}======================================${NC}"
echo -e "Region: ${YELLOW}$REGION${NC}"
echo -e "Method: ${YELLOW}$DEPLOY_METHOD${NC}"
echo -e "Labs to deploy: ${YELLOW}$TOTAL_LABS${NC} (${LAB_NUMBERS})"
echo -e "${GREEN}======================================${NC}"
echo ""

# Warning for deploying many labs
if [ $TOTAL_LABS -gt 5 ]; then
    echo -e "${RED}⚠️  WARNING: You are about to deploy $TOTAL_LABS labs!${NC}"
    echo -e "${RED}This could result in significant AWS charges.${NC}"
    echo ""
    read -p "Are you sure you want to continue? (type 'yes' to confirm) " -r
    echo
    if [[ ! $REPLY == "yes" ]]; then
        echo -e "${YELLOW}Deployment cancelled${NC}"
        exit 0
    fi
fi

# Deploy each lab
DEPLOYED=0
FAILED=0

for lab_num in $LAB_NUMBERS; do
    # Find lab directory
    LAB_DIR=$(find . -maxdepth 1 -type d -name "lab-$(printf '%02d' $lab_num)-*" | head -n 1)

    if [ -z "$LAB_DIR" ]; then
        echo -e "${RED}✗ Lab $lab_num not found${NC}"
        ((FAILED++))
        continue
    fi

    LAB_NAME=$(basename "$LAB_DIR")
    echo ""
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BLUE}Deploying: $LAB_NAME${NC}"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

    cd "$LAB_DIR"

    # Check if deployment script exists
    if [ -f "scripts/deploy.sh" ]; then
        export AWS_REGION=$REGION
        if ./scripts/deploy.sh; then
            echo -e "${GREEN}✓ Successfully deployed $LAB_NAME${NC}"
            ((DEPLOYED++))
        else
            echo -e "${RED}✗ Failed to deploy $LAB_NAME${NC}"
            ((FAILED++))
        fi
    else
        echo -e "${YELLOW}⚠ Deployment script not found for $LAB_NAME${NC}"
        ((FAILED++))
    fi

    cd - > /dev/null
done

# Summary
echo ""
echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}Deployment Summary${NC}"
echo -e "${GREEN}======================================${NC}"
echo -e "Total labs: ${BLUE}$TOTAL_LABS${NC}"
echo -e "Successfully deployed: ${GREEN}$DEPLOYED${NC}"
echo -e "Failed: ${RED}$FAILED${NC}"
echo -e "${GREEN}======================================${NC}"
echo ""

if [ $DEPLOYED -gt 0 ]; then
    echo -e "${YELLOW}⚠️  IMPORTANT: Remember to cleanup resources when done!${NC}"
    echo -e "${YELLOW}Run: ./cleanup-all.sh --labs $LABS${NC}"
    echo ""
fi

# Exit with error if any deployments failed
if [ $FAILED -gt 0 ]; then
    exit 1
fi
