#!/bin/bash

# Validate All CloudFormation Templates
# Checks syntax and validates all CloudFormation templates in the repository

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

REGION="${AWS_REGION:-us-east-1}"

echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}Template Validation${NC}"
echo -e "${GREEN}======================================${NC}"
echo ""

TOTAL=0
VALID=0
INVALID=0

# Find all CloudFormation templates
TEMPLATES=$(find . -type f -path "*/cloudformation/template.yaml" | sort)

if [ -z "$TEMPLATES" ]; then
    echo -e "${RED}No CloudFormation templates found${NC}"
    exit 1
fi

for template in $TEMPLATES; do
    ((TOTAL++))

    # Extract lab name from path
    LAB_NAME=$(echo "$template" | cut -d'/' -f2)

    echo -e "${BLUE}Validating:${NC} $LAB_NAME"

    # Validate template
    if aws cloudformation validate-template \
        --template-body file://$template \
        --region $REGION \
        > /dev/null 2>&1; then
        echo -e "  ${GREEN}✓ Valid${NC}"
        ((VALID++))
    else
        echo -e "  ${RED}✗ Invalid${NC}"
        ((INVALID++))

        # Show error details
        echo -e "${YELLOW}Error details:${NC}"
        aws cloudformation validate-template \
            --template-body file://$template \
            --region $REGION 2>&1 || true
        echo ""
    fi
done

echo ""
echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}Validation Summary${NC}"
echo -e "${GREEN}======================================${NC}"
echo -e "Total templates: ${BLUE}$TOTAL${NC}"
echo -e "Valid: ${GREEN}$VALID${NC}"
echo -e "Invalid: ${RED}$INVALID${NC}"
echo -e "${GREEN}======================================${NC}"

if [ $INVALID -gt 0 ]; then
    echo ""
    echo -e "${RED}Some templates have validation errors${NC}"
    exit 1
else
    echo ""
    echo -e "${GREEN}✓ All templates are valid!${NC}"
    exit 0
fi
