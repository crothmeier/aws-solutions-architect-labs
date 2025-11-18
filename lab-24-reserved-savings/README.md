# Lab 24: Reserved Instances and Savings Plans Strategy

**Difficulty:** Advanced
**Estimated Time:** 90 minutes
**Cost:** Minimal (comparison and planning only)

## Objectives

1. Understand Reserved Instances (RIs) vs Savings Plans
2. Analyze usage patterns for commitment decisions
3. Calculate ROI for reservations vs on-demand
4. Implement cost allocation tagging strategy
5. Cover EC2, RDS, and Fargate with appropriate plans
6. Create reservation purchase recommendations
7. Monitor RI/SP utilization and coverage
8. Build a multi-year cost optimization strategy

## Architecture

```
┌──────────────────────────────────────────────────────────────────┐
│              Cost Optimization Strategy                          │
│                                                                  │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │           Usage Analysis (30-90 days)                      │ │
│  │  • EC2: Instance families, regions, utilization           │ │
│  │  • RDS: Database engines, instance types                  │ │
│  │  • Fargate: Task definitions, CPU/memory                  │ │
│  │  • Lambda: Memory/duration patterns                       │ │
│  └──────────────────────┬─────────────────────────────────────┘ │
│                         │                                        │
│  ┌──────────────────────▼─────────────────────────────────────┐ │
│  │         Purchase Recommendations                           │ │
│  │                                                            │ │
│  │  Reserved Instances (EC2, RDS):                           │ │
│  │    ✓ Specific instance type commitment                    │ │
│  │    ✓ 1 or 3 year terms                                    │ │
│  │    ✓ Standard: Up to 72% savings                          │ │
│  │    ✓ Convertible: Up to 54% savings, exchangeable         │ │
│  │    ✓ Regional or Zonal scope                              │ │
│  │                                                            │ │
│  │  Compute Savings Plans:                                   │ │
│  │    ✓ Flexible across instance families                    │ │
│  │    ✓ Applies to EC2, Fargate, Lambda                      │ │
│  │    ✓ Up to 66% savings                                    │ │
│  │    ✓ 1 or 3 year commitment                               │ │
│  │    ✓ Hourly commitment ($X/hour)                          │ │
│  │                                                            │ │
│  │  EC2 Instance Savings Plans:                              │ │
│  │    ✓ Specific instance family                             │ │
│  │    ✓ Any size, OS, tenancy in family                      │ │
│  │    ✓ Up to 72% savings                                    │ │
│  │    ✓ More flexible than RIs                               │ │
│  └──────────────────────┬─────────────────────────────────────┘ │
│                         │                                        │
│  ┌──────────────────────▼─────────────────────────────────────┐ │
│  │         Cost Allocation & Tracking                         │ │
│  │  • Tag-based attribution                                  │ │
│  │  • Coverage reports (% covered by RIs/SPs)                │ │
│  │  • Utilization reports (% of RIs/SPs used)                │ │
│  │  • Recommendations for additional purchases               │ │
│  └────────────────────────────────────────────────────────────┘ │
│                                                                  │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │         Example Savings Calculation                        │ │
│  │                                                            │ │
│  │  Workload: 10x m5.xlarge (24/7, us-east-1)               │ │
│  │                                                            │ │
│  │  On-Demand:     $1,752/month × 10 = $17,520/month        │ │
│  │  3-yr Standard RI:  $1,044/month × 10 = $10,440/month    │ │
│  │  3-yr Compute SP:   $1,089/month × 10 = $10,890/month    │ │
│  │                                                            │ │
│  │  Annual Savings (3-yr Standard RI): $84,960              │ │
│  │  ROI: 40% over 3 years                                    │ │
│  └────────────────────────────────────────────────────────────┘ │
└──────────────────────────────────────────────────────────────────┘
```

## Key Concepts

### Reserved Instances vs Savings Plans

| Feature | Reserved Instances | Savings Plans |
|---------|-------------------|---------------|
| Commitment | Specific instance type | Spend commitment ($/hour) |
| Flexibility | Limited (Standard) or Moderate (Convertible) | High (Compute) or Moderate (EC2 Instance) |
| Discount | Up to 72% | Up to 66-72% |
| Services | EC2, RDS, ElastiCache, Redshift, OpenSearch | EC2, Fargate, Lambda |
| Term | 1 or 3 years | 1 or 3 years |
| Payment | All/Partial/No upfront | All/Partial/No upfront |
| Best For | Stable, predictable workloads | Dynamic, evolving workloads |

### Decision Matrix

**Use Reserved Instances When:**
- Workload is stable and predictable
- Specific instance type/size known
- Database workloads (RDS RIs)
- Maximum savings needed (3-yr Standard RI)

**Use Compute Savings Plans When:**
- Workload may change over time
- Need flexibility across instance families
- Using EC2, Fargate, and Lambda
- Modern cloud-native architecture

**Use EC2 Instance Savings Plans When:**
- Committed to instance family but size may vary
- Need flexibility within family
- Balance of savings and flexibility

## Lab Activities

### Activity 1: Analyze Current Usage
```bash
# Get EC2 usage recommendations
aws ce get-reservation-purchase-recommendation \
  --service EC2 \
  --lookback-period THIRTY_DAYS \
  --payment-option NO_UPFRONT \
  --term ONE_YEAR

# Get Savings Plans recommendations
aws ce get-savings-plans-purchase-recommendation \
  --savings-plans-type COMPUTE_SP \
  --lookback-period THIRTY_DAYS \
  --payment-option NO_UPFRONT \
  --term ONE_YEAR
```

### Activity 2: Calculate ROI
```bash
python3 cost-calculator/roi-calculator.py \
  --instance-type m5.xlarge \
  --count 10 \
  --hours-per-month 730 \
  --term 3
```

### Activity 3: Monitor Utilization
```bash
# Check RI utilization
aws ce get-reservation-utilization \
  --time-period Start=2024-01-01,End=2024-12-31 \
  --granularity MONTHLY

# Check Savings Plans utilization
aws ce get-savings-plans-utilization \
  --time-period Start=2024-01-01,End=2024-12-31 \
  --granularity MONTHLY
```

## Deployment

```bash
cd lab-24-reserved-savings
./scripts/deploy.sh  # Deploys analysis tools and dashboards
```

## ROI Calculator

```bash
python3 cost-calculator/estimate.py
# Interactive calculator for RI vs SP vs On-Demand comparison
```

## Practice Questions

See `exam-questions/questions.md` for 10 SAA-C03 questions.

## Additional Resources

- [Reserved Instances](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/ec2-reserved-instances.html)
- [Savings Plans](https://aws.amazon.com/savingsplans/)
- [Cost Explorer Recommendations](https://docs.aws.amazon.com/cost-management/latest/userguide/ce-recommendations.html)
