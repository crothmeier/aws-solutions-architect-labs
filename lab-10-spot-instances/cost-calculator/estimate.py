#!/usr/bin/env python3
"""Lab 10: Spot Instance Cost Calculator"""

print("""
======================================================================
Lab 10: EC2 Spot Instances - Cost Comparison
======================================================================

Monthly Cost Analysis (4 instances total):
----------------------------------------------------------------------

Scenario 1: ALL On-Demand (t3.medium × 4)
----------------------------------------------------------------------
4x t3.medium On-Demand  $121.94  ($0.0416/hour × 4 × 730 hours)

Scenario 2: ALL Reserved Instances (1-year, no upfront)
----------------------------------------------------------------------
4x t3.medium Reserved   $ 84.68  (30% savings)

Scenario 3: MIXED (2 On-Demand + 2 Spot) - RECOMMENDED
----------------------------------------------------------------------
2x t3.medium On-Demand  $ 60.97  ($0.0416/hour × 2 × 730)
2x t3.medium Spot       $ 12.53  ($0.0086/hour × 2 × 730, 79% off)
----------------------------------------------------------------------
TOTAL MONTHLY           $ 73.50  (40% overall savings)

Scenario 4: ALL Spot Instances (t3.medium × 4)
----------------------------------------------------------------------
4x t3.medium Spot       $ 25.06  (79% savings, risk: interruptions)

======================================================================
COST COMPARISON SUMMARY
======================================================================
Strategy                 Monthly    Annual     Savings
----------------------------------------------------------------------
All On-Demand            $121.94   $1,463.28      0%
Mixed (2 OD + 2 Spot)    $ 73.50   $  882.00     40%
All Reserved (1yr)       $ 84.68   $1,016.16     30%
All Reserved (3yr)       $ 60.97   $  731.64     50%
All Spot                 $ 25.06   $  300.72     79%
======================================================================

BEST PRACTICES
----------------------------------------------------------------------
1. Use Mixed Instances for Production:
   - On-Demand for baseline (reliability)
   - Spot for burst capacity (cost savings)

2. Diversify Instance Types:
   - Use 3-5 different types (t3.medium, t3a.medium, m5.large)
   - Reduces interruption risk
   - Better capacity availability

3. Use capacity-optimized Allocation:
   - Spot instances in pools with most capacity
   - Lower interruption rate

4. Monitor Interruption Rate:
   - Track via CloudWatch
   - < 5% interruption rate is good
   - Adjust strategy if higher

5. Implement Graceful Shutdown:
   - Use EventBridge for 2-min warnings
   - Save state, drain connections
   - Retry logic for fault tolerance

======================================================================
WORKLOAD RECOMMENDATIONS
======================================================================

Stateless Web Apps:       Mixed (2 OD + variable Spot)
Batch Processing:         100% Spot (with checkpointing)
Databases:                100% On-Demand or Reserved
CI/CD:                    100% Spot
Development/Testing:      100% Spot
Data Analytics:           Mixed or 100% Spot

======================================================================
ANNUAL SAVINGS EXAMPLES
======================================================================

Small Fleet (10 instances):
  All On-Demand:          $3,658.20/year
  Mixed (40% Spot):       $2,205.00/year → SAVE $1,453/year

Medium Fleet (50 instances):
  All On-Demand:          $18,291.00/year
  Mixed (40% Spot):       $11,025.00/year → SAVE $7,266/year

Large Fleet (200 instances):
  All On-Demand:          $73,164.00/year
  Mixed (40% Spot):       $44,100.00/year → SAVE $29,064/year

======================================================================
""")
