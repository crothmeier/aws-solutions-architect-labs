#!/usr/bin/env python3
"""Lab 09: EKS Cost Calculator"""

print("""
======================================================================
Lab 09: Amazon EKS - Cost Estimate
======================================================================

Monthly Cost Breakdown (2 t3.medium nodes):
----------------------------------------------------------------------
EKS Control Plane    $ 73.00  ($0.10/hour × 730 hours)
EC2 Worker Nodes     $ 60.74  ($0.0416/hour × 2 × 730 hours)
EBS Volumes          $  8.00  (20GB gp3 × 2 nodes × $0.08/GB)
NAT Gateway          $ 32.85  ($0.045/hour × 730 hours)
Data Transfer        $  5.00  (Estimate)
----------------------------------------------------------------------
TOTAL MONTHLY        $179.59
======================================================================

Cost Optimization Strategies:
----------------------------------------------------------------------
1. Use Fargate for Variable Workloads
   - No node costs, pay only for pods
   - Good for batch jobs, CI/CD

2. Use Spot Instances for Worker Nodes (70% savings)
   - t3.medium Spot: ~$0.0125/hour vs $0.0416 on-demand
   - Monthly savings: ~$42/month per node

3. Right-size Node Instance Types
   - Monitor utilization, adjust sizes
   - Use mixed instance types

4. Share Clusters
   - Use namespaces for multiple apps
   - Amortize control plane cost

5. Delete Idle Clusters
   - Dev/test clusters when not in use
   - Use scheduled start/stop

6. Use Cluster Autoscaler
   - Scale down during low usage
   - Match capacity to demand

======================================================================
Comparison:
----------------------------------------------------------------------
Current (2 nodes):              $179.59/month
With Spot nodes (70% off):      $137.59/month
Fargate only (variable):        $ 73.00/month + pod costs
ECS Alternative:                $  0.00 control plane + resources
======================================================================

Annual Estimates:
  On-Demand:                    $2,155.08
  With Spot Nodes:              $1,651.08 (save $504/year)
  Reserved Instances (3yr):     $1,508.04 (save $647/year)
======================================================================
""")
