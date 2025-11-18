# Lab 24: Practice Exam Questions

## SAA-C03 Practice Questions - Reserved Instances and Savings Plans

### Question 1
A company has stable EC2 workloads running 24/7 with m5.2xlarge instances. They want maximum savings. Which option provides the HIGHEST discount?

A. 1-year Compute Savings Plan, No Upfront
B. 3-year Standard Reserved Instance, All Upfront
C. 3-year Convertible Reserved Instance, Partial Upfront
D. Spot Instances

**Answer: B**

**Explanation:**
Discount comparison for stable workloads:
- **3-year Standard RI, All Upfront**: Up to 72% savings (HIGHEST)
- 3-year Convertible RI, All Upfront: Up to 54% savings
- 3-year Compute Savings Plan: Up to 66% savings
- 1-year options: Lower savings (40-50%)
- Spot: Up to 90% but can be interrupted (not suitable for 24/7 stable workloads)

Standard RI is best when:
- Workload is predictable and stable
- Instance type won't change
- Maximum savings needed

**Domain:** Cost-Optimized Architectures (20%)

---

### Question 2
What is the key difference between Reserved Instances and Savings Plans?

A. Reserved Instances are cheaper
B. Savings Plans commit to spend ($/hour), RIs commit to instance configuration
C. Reserved Instances can be used with Lambda
D. Savings Plans require 5-year commitment

**Answer: B**

**Explanation:**
Key differences:
- **Reserved Instances**: Commit to specific instance type, family, size, OS, tenancy, region
- **Savings Plans**: Commit to consistent spend amount ($/hour) with flexibility

Savings Plans advantages:
- Flexibility across instance families, sizes, regions, OS
- Apply to EC2, Fargate, Lambda (Compute SP)
- Easier to manage with changing workloads

RIs advantages:
- Slightly higher discounts for specific instance types
- Available for RDS, ElastiCache, Redshift, OpenSearch

**Domain:** Cost-Optimized Architectures (20%)

---

### Question 3
A company's workload uses different instance types across multiple regions and may migrate to containers. Which commitment option provides the MOST flexibility?

A. Regional Standard Reserved Instances
B. Zonal Reserved Instances
C. Compute Savings Plan
D. EC2 Instance Savings Plan

**Answer: C**

**Explanation:**
**Compute Savings Plan** offers maximum flexibility:
- Works across **any instance family, size, OS, tenancy, region**
- Applies to **EC2, Fargate, and Lambda**
- Perfect for evolving, cloud-native architectures
- Up to 66% savings

Flexibility ranking (most to least):
1. Compute Savings Plan (highest flexibility)
2. EC2 Instance Savings Plan (within instance family)
3. Convertible RI (can exchange)
4. Standard RI (least flexibility)

**Domain:** Cost-Optimized Architectures (20%)

---

### Question 4
A Reserved Instance shows 60% utilization in Cost Explorer. What does this indicate?

A. 60% cost savings achieved
B. RI is being used 60% of the time; wasted capacity exists
C. Need to purchase more RIs
D. RI performance is at 60%

**Answer: B**

**Explanation:**
**Utilization** measures how much of purchased RI capacity is actually used:
- 100% utilization: Fully used (optimal)
- 60% utilization: Only 60% used, 40% wasted
- Goal: Maintain 90%+ utilization

**Coverage** is different metric:
- Percentage of instances covered by RIs
- Low coverage = opportunity to purchase more RIs

Actions for low utilization:
- Reduce number of RIs
- Resize instances to match RI capacity
- Sell unused RIs on Reserved Instance Marketplace (Standard RIs only)

**Domain:** Cost-Optimized Architectures (20%)

---

### Question 5
Which AWS services can be covered by Savings Plans? (Choose TWO)

A. EC2
B. RDS
C. Fargate
D. DynamoDB
E. S3

**Answer: A, C**

**Explanation:**
**Compute Savings Plans** cover:
- **EC2** (all instance families, sizes, regions)
- **Fargate** (ECS and EKS)
- **Lambda** (duration charges)

**EC2 Instance Savings Plans** cover:
- Specific EC2 instance family (any size, OS, tenancy)

**Reserved Instances** (separate from Savings Plans) cover:
- RDS, ElastiCache, Redshift, OpenSearch, DynamoDB (Reserved Capacity)

**Domain:** Cost-Optimized Architectures (20%)

---

### Question 6
What is the difference between Standard and Convertible Reserved Instances?

A. Convertible RIs can be exchanged for different instance types
B. Standard RIs provide higher discounts
C. Convertible RIs can be sold on RI Marketplace
D. Both A and B

**Answer: D**

**Explanation:**
**Standard RIs:**
- Up to 72% savings (highest)
- Cannot modify instance family
- Can be sold on Reserved Instance Marketplace
- Best for stable, unchanging workloads

**Convertible RIs:**
- Up to 54% savings (lower than Standard)
- **Can exchange for different instance families** during term
- Cannot be sold on Marketplace
- Best for workloads that may need different instance types

Both offer 1 or 3-year terms with payment options (All/Partial/No Upfront).

**Domain:** Cost-Optimized Architectures (20%)

---

### Question 7
A company purchased 10 m5.xlarge Reserved Instances in us-east-1. They're now running 5x m5.xlarge and 10x m5.large in us-east-1. How many instances are covered by the RIs?

A. 5 instances (only exact matches)
B. 15 instances (5 xlarge + 10 large)
C. 10 instances
D. 20 instances (normalized units)

**Answer: B**

**Explanation:**
Regional Reserved Instances use **normalized units** for sizing flexibility within the same instance family:
- m5.large = 2 units
- m5.xlarge = 4 units
- m5.2xlarge = 8 units

Purchased: 10x m5.xlarge = 10 × 4 = 40 units
Usage:
- 5x m5.xlarge = 5 × 4 = 20 units
- 10x m5.large = 10 × 2 = 20 units
- Total: 40 units

Result: **All instances covered** (5 xlarge + 10 large = 15 instances total)

**Domain:** Cost-Optimized Architectures (20%)

---

### Question 8
When should you choose Reserved Instances over Savings Plans?

A. For maximum flexibility across instance families
B. When using containerized workloads
C. For RDS database instances
D. For Lambda functions

**Answer: C**

**Explanation:**
Choose **Reserved Instances** when:
- **RDS, ElastiCache, Redshift, OpenSearch** (not covered by Savings Plans)
- Maximum savings needed for specific instance type
- Workload is extremely stable and predictable

Choose **Savings Plans** when:
- Need flexibility (EC2, Fargate, Lambda)
- Workload may change over time
- Cloud-native, containerized architectures
- Want simpler management

**Savings Plans don't cover:**
- RDS
- ElastiCache
- Redshift
- OpenSearch

For these services, use Reserved Instances instead.

**Domain:** Cost-Optimized Architectures (20%)

---

### Question 9
A 3-year Reserved Instance was purchased 1 year ago. The workload is moving to containers. What options are available?

A. Cancel the RI and get a full refund
B. Convert to Convertible RI (if currently Standard)
C. Sell on Reserved Instance Marketplace (if Standard RI)
D. Exchange for Compute Savings Plan

**Answer: C**

**Explanation:**
Options with active Reserved Instances:

**Standard RI:**
- **Sell on RI Marketplace** (most common option)
- Cannot convert to Convertible
- Cannot exchange for Savings Plans

**Convertible RI:**
- **Exchange for different instance family** within RI program
- Cannot sell on Marketplace
- Must remain within RI ecosystem

**Cannot do:**
- Get refunds (no cancellation option)
- Convert Standard to Convertible
- Exchange RIs for Savings Plans

**Lesson:** Choose Convertible RIs if workload flexibility is anticipated.

**Domain:** Cost-Optimized Architectures (20%)

---

### Question 10
What is the recommended strategy for cost optimization using a combination of pricing models?

A. Use only Spot Instances for maximum savings
B. Use Reserved capacity for baseline, On-Demand for variability
C. Use RIs for base load, Savings Plans for growth, Spot for burst
D. Use only On-Demand to avoid commitments

**Answer: C**

**Explanation:**
**Optimal strategy (Best Practice):**
1. **Reserved Instances/Savings Plans**: Steady baseline workload (60-80% of capacity)
2. **On-Demand**: Unexpected peaks, testing (10-20%)
3. **Spot Instances**: Fault-tolerant burst capacity (0-30%)

Example for web application:
- Base: 10x m5.xlarge (Reserved - 3 year) - 72% savings
- Variable: Auto Scaling 0-5 instances (On-Demand) - flexibility
- Burst: 0-10 Spot instances - 70% savings, can be interrupted

Benefits:
- Maximum cost savings
- Flexibility for growth
- Resilience to Spot interruptions
- Optimal resource utilization

**Domain:** Cost-Optimized Architectures (20%)

---

## Key Topics Covered

1. Reserved Instances vs Savings Plans
2. Standard vs Convertible RIs
3. Utilization and coverage metrics
4. Normalized units for size flexibility
5. Commitment strategies
6. Service coverage (EC2, Fargate, Lambda, RDS)
7. RI Marketplace
8. Combined pricing strategies

## Next Steps

- Complete Lab 25 for comprehensive optimization
- Use AWS Cost Explorer for RI/SP recommendations
- Calculate ROI for your workloads
