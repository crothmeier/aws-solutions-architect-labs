#!/bin/bash

# Cleanup All Labs Script
# Deletes resources created by one or more labs

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Default configuration
REGION="${AWS_REGION:-us-east-1}"
LABS=""
FORCE=false

# Usage function
usage() {
    echo -e "${GREEN}AWS SAA Labs - Cleanup Script${NC}"
    echo ""
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  -r, --region REGION       AWS region (default: us-east-1)"
    echo "  -l, --labs LABS           Comma-separated lab numbers (e.g., 1,2,3 or 1-5)"
    echo "  -f, --force               Skip confirmation prompt"
    echo "  -h, --help                Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0 --labs 1,2,3           # Cleanup labs 1, 2, and 3"
    echo "  $0 --labs 1-5             # Cleanup labs 1 through 5"
    echo "  $0 --labs all             # Cleanup all 25 labs"
    echo "  $0 --labs 1,2 --force     # Cleanup without confirmation"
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
        -f|--force)
            FORCE=true
            shift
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

echo -e "${YELLOW}======================================${NC}"
echo -e "${YELLOW}AWS SAA Labs - Cleanup${NC}"
echo -e "${YELLOW}======================================${NC}"
echo -e "Region: ${BLUE}$REGION${NC}"
echo -e "Labs to cleanup: ${BLUE}$TOTAL_LABS${NC} (${LAB_NUMBERS})"
echo -e "${YELLOW}======================================${NC}"
echo ""

# Confirmation
if [ "$FORCE" != true ]; then
    echo -e "${RED}⚠️  WARNING: This will DELETE all resources for the selected labs!${NC}"
    echo -e "${RED}This action CANNOT be undone!${NC}"
    echo ""
    read -p "Type 'yes' to confirm cleanup: " -r
    echo
    if [[ ! $REPLY == "yes" ]]; then
        echo -e "${GREEN}Cleanup cancelled${NC}"
        exit 0
    fi
fi

# Cleanup each lab
CLEANED=0
FAILED=0

for lab_num in $LAB_NUMBERS; do
    # Find lab directory
    LAB_DIR=$(find . -maxdepth 1 -type d -name "lab-$(printf '%02d' $lab_num)-*" | head -n 1)

    if [ -z "$LAB_DIR" ]; then
        echo -e "${YELLOW}⚠ Lab $lab_num not found${NC}"
        continue
    fi

    LAB_NAME=$(basename "$LAB_DIR")
    echo ""
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BLUE}Cleaning up: $LAB_NAME${NC}"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

    cd "$LAB_DIR"

    # Check if cleanup script exists
    if [ -f "scripts/cleanup.sh" ]; then
        export AWS_REGION=$REGION
        # Run cleanup script with 'yes' piped to it
        if echo "yes" | ./scripts/cleanup.sh; then
            echo -e "${GREEN}✓ Successfully cleaned up $LAB_NAME${NC}"
            ((CLEANED++))
        else
            echo -e "${RED}✗ Failed to cleanup $LAB_NAME${NC}"
            ((FAILED++))
        fi
    else
        echo -e "${YELLOW}⚠ Cleanup script not found for $LAB_NAME${NC}"

        # Try direct CloudFormation stack deletion
        STACK_NAME="lab$(printf '%02d' $lab_num)-*"
        echo -e "${YELLOW}Attempting direct stack deletion...${NC}"

        STACKS=$(aws cloudformation list-stacks \
            --region $REGION \
            --stack-status-filter CREATE_COMPLETE UPDATE_COMPLETE \
            --query "StackSummaries[?starts_with(StackName, 'lab$(printf '%02d' $lab_num)')].StackName" \
            --output text 2>/dev/null || echo "")

        if [ ! -z "$STACKS" ]; then
            for stack in $STACKS; do
                echo -e "${YELLOW}Deleting stack: $stack${NC}"
                aws cloudformation delete-stack --stack-name $stack --region $REGION
            done
            ((CLEANED++))
        else
            ((FAILED++))
        fi
    fi

    cd - > /dev/null
done

# Summary
echo ""
echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}Cleanup Summary${NC}"
echo -e "${GREEN}======================================${NC}"
echo -e "Total labs: ${BLUE}$TOTAL_LABS${NC}"
echo -e "Successfully cleaned: ${GREEN}$CLEANED${NC}"
echo -e "Failed: ${RED}$FAILED${NC}"
echo -e "${GREEN}======================================${NC}"
echo ""

if [ $CLEANED -gt 0 ]; then
    echo -e "${GREEN}✓ Cleanup complete!${NC}"
    echo -e "${YELLOW}Note: Some resources may take a few minutes to fully delete${NC}"
    echo ""
fi

# Verify cleanup
echo -e "${BLUE}Verifying remaining CloudFormation stacks...${NC}"
REMAINING=$(aws cloudformation list-stacks \
    --region $REGION \
    --stack-status-filter CREATE_COMPLETE UPDATE_COMPLETE \
    --query "StackSummaries[?starts_with(StackName, 'lab')].StackName" \
    --output text 2>/dev/null || echo "")

if [ ! -z "$REMAINING" ]; then
    echo -e "${YELLOW}Warning: The following stacks are still present:${NC}"
    echo "$REMAINING"
    echo -e "${YELLOW}They may still be deleting. Check AWS Console for status.${NC}"
else
    echo -e "${GREEN}✓ No lab stacks found in region $REGION${NC}"
fi

# Exit with error if any cleanups failed
if [ $FAILED -gt 0 ]; then
    exit 1
fi
