#!/bin/bash

# Estimate All Labs Costs
# Runs cost estimation for all labs and generates summary

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}AWS SAA Labs - Cost Estimation${NC}"
echo -e "${GREEN}======================================${NC}"
echo ""

# Check if Python is available
if ! command -v python3 &> /dev/null; then
    echo -e "${RED}Error: Python 3 is not installed${NC}"
    exit 1
fi

TOTAL_MONTHLY=0
TOTAL_HOURLY=0
LAB_COUNT=0

# Summary file
SUMMARY_FILE="cost-summary.txt"
> $SUMMARY_FILE

echo -e "${BLUE}Calculating costs for all labs...${NC}"
echo ""

# Find all cost calculators
for lab_dir in lab-*/; do
    if [ -f "${lab_dir}cost-calculator/estimate.py" ]; then
        LAB_NAME=$(basename "$lab_dir")
        ((LAB_COUNT++))

        echo -e "${YELLOW}Lab $LAB_COUNT: $LAB_NAME${NC}"

        cd "$lab_dir/cost-calculator"

        # Run cost estimator and capture output
        OUTPUT=$(python3 estimate.py 2>/dev/null || echo "ERROR")

        if [ "$OUTPUT" != "ERROR" ]; then
            # Extract monthly cost from output
            MONTHLY=$(echo "$OUTPUT" | grep -i "Monthly Cost:" | head -n1 | grep -oP '\$[0-9]+\.[0-9]+' || echo "\$0.00")
            HOURLY=$(echo "$OUTPUT" | grep -i "Hourly Cost:" | head -n1 | grep -oP '\$[0-9]+\.[0-9]+' || echo "\$0.00")

            echo -e "  Hourly: ${GREEN}$HOURLY${NC}"
            echo -e "  Monthly: ${GREEN}$MONTHLY${NC}"

            # Add to summary
            printf "%-40s %15s %15s\n" "$LAB_NAME" "$HOURLY" "$MONTHLY" >> ../../$SUMMARY_FILE

            # Extract numeric values for totaling
            MONTHLY_NUM=$(echo "$MONTHLY" | tr -d '$' || echo "0")
            HOURLY_NUM=$(echo "$HOURLY" | tr -d '$' || echo "0")

            TOTAL_MONTHLY=$(echo "$TOTAL_MONTHLY + $MONTHLY_NUM" | bc 2>/dev/null || echo "$TOTAL_MONTHLY")
            TOTAL_HOURLY=$(echo "$TOTAL_HOURLY + $HOURLY_NUM" | bc 2>/dev/null || echo "$TOTAL_HOURLY")
        else
            echo -e "  ${RED}✗ Cost calculation failed${NC}"
        fi

        cd - > /dev/null
        echo ""
    fi
done

# Generate summary report
echo ""
echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}Cost Summary Report${NC}"
echo -e "${GREEN}======================================${NC}"
echo ""

printf "${BLUE}%-40s %15s %15s${NC}\n" "Lab Name" "Hourly Cost" "Monthly Cost"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
cat $SUMMARY_FILE
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Format totals
TOTAL_MONTHLY_FMT=$(printf "%.2f" $TOTAL_MONTHLY 2>/dev/null || echo "0.00")
TOTAL_HOURLY_FMT=$(printf "%.4f" $TOTAL_HOURLY 2>/dev/null || echo "0.0000")

printf "${GREEN}%-40s %15s %15s${NC}\n" "TOTAL (All $LAB_COUNT Labs)" "\$$TOTAL_HOURLY_FMT" "\$$TOTAL_MONTHLY_FMT"
echo ""

# Additional insights
echo -e "${YELLOW}Cost Insights:${NC}"
echo -e "  • Running ALL labs 24/7: ~\$${TOTAL_MONTHLY_FMT}/month"
echo -e "  • Running ALL labs for 2 hours: ~\$$(echo "$TOTAL_HOURLY_FMT * 2" | bc)/session"
echo -e "  • Running 1 lab per day (2h each): ~\$$(echo "$TOTAL_HOURLY_FMT * 2 / $LAB_COUNT" | bc)/day"
echo ""

echo -e "${GREEN}Recommendations:${NC}"
echo -e "  ✓ Deploy only 1-2 labs at a time"
echo -e "  ✓ Always run cleanup scripts after studying"
echo -e "  ✓ Use AWS Free Tier when possible"
echo -e "  ✓ Study during off-peak hours if using Spot instances"
echo -e "  ✓ Set up AWS Budgets (Lab 21) to monitor spending"
echo ""

echo -e "${BLUE}Full cost breakdown saved to: ${NC}cost-summary.txt"
echo ""
