#!/usr/bin/env python3
"""Lab 08: ECS Fargate Cost Calculator"""

print("""
======================================================================
Lab 08: ECS Fargate - Cost Estimate
======================================================================

Monthly Cost Breakdown (2 tasks, 0.25 vCPU, 0.5 GB each):
----------------------------------------------------------------------
Fargate vCPU         $14.78  ($0.04048/vCPU/hr × 0.25 × 2 × 730h)
Fargate Memory       $ 3.25  ($0.004445/GB/hr × 0.5 × 2 × 730h)
ALB (base + LCU)     $18.00  (Base + minimal LCU)
ECR Storage          $ 0.10  ($0.10/GB for small images)
CloudWatch Logs      $ 0.50  (Minimal ingestion)
Data Transfer        $ 1.00  (Estimate)
----------------------------------------------------------------------
TOTAL MONTHLY        $37.63
======================================================================

Cost Optimization Tips:
1. Use Fargate Spot for 70% savings (non-production)
2. Right-size task CPU/memory allocation
3. Implement ECR lifecycle policies
4. Use CloudWatch Logs retention policies
5. Consider EC2 launch type for sustained workloads

Annual Estimates:
  On-Demand:           $451.56
  With Fargate Spot:   $135.47 (70% savings)
======================================================================
""")
