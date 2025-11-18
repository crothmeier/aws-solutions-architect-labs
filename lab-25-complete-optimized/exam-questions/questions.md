# Lab 25: Practice Exam Questions

## SAA-C03 Practice Questions - Comprehensive Cost Optimization

### Question 1 (Scenario-based)
A company runs a 3-tier web application with:
- Web tier: Variable traffic (10-50 instances)
- App tier: Stable background processing (10 instances 24/7)
- Data tier: PostgreSQL RDS Multi-AZ

What is the MOST cost-optimized architecture?

A. All On-Demand instances
B. All Spot Instances for maximum savings
C. Reserved/Savings Plans for base capacity, On-Demand + Spot for web tier scaling
D. All Reserved Instances

**Answer: C**

**Explanation:**
Optimal strategy by tier:
- **Web tier (variable)**: Base 10 instances (Reserved/SP) + 0-40 scaling (Spot for burst with On-Demand fallback)
- **App tier (stable)**: 10x 3-year Reserved Instances or Compute Savings Plan (72% savings)
- **Data tier**: RDS Reserved Instance for Multi-AZ (up to 60% savings)

This approach:
- Saves 60-72% on baseline workload
- Maintains flexibility for traffic spikes
- Uses Spot for cost-effective burst capacity
- Balances cost and reliability

**Domain:** Cost-Optimized Architectures (20%)

---

### Question 2
For static web content delivery, which combination provides the lowest cost and best performance?

A. S3 Standard + EC2 web servers
B. S3 + CloudFront CDN
C. EC2 with EBS
D. EFS with EC2

**Answer: B**

**Explanation:**
**S3 + CloudFront** is optimal for static content:
- S3: Low-cost storage ($0.023/GB)
- CloudFront: Edge caching reduces S3 requests by 80-90%
- Benefits:
  - Lower S3 request costs
  - Reduced data transfer costs
  - Better performance (edge locations)
  - No server management

Cost example (1TB content, 10TB transfer):
- S3 + CloudFront: ~$100/month
- EC2 alternative: ~$500/month (instances + storage + bandwidth)

Additional optimization: Use S3 lifecycle policies for older content.

**Domain:** High-Performing Architectures (24%) + Cost-Optimized (20%)

---

### Question 3
A database workload requires high availability but reads significantly outweigh writes (90% reads). How can you optimize costs while maintaining performance?

A. Use larger RDS instance
B. Deploy RDS Multi-AZ with read replicas for read traffic
C. Use DynamoDB instead
D. Deploy multiple primary RDS instances

**Answer: B**

**Explanation:**
**RDS Multi-AZ + Read Replicas** strategy:
- **Primary (Multi-AZ)**: Handle writes, automatic failover (smaller instance possible)
- **Read Replicas**: Distribute read traffic across 1-5 replicas
- Cost optimization:
  - Primary: db.t3.medium Multi-AZ with Reserved Instance
  - Replicas: db.t3.small On-Demand (scale as needed)
  - Cost: ~40% less than larger primary instance

Benefits:
- Improved performance (read scaling)
- High availability (Multi-AZ)
- Cost-effective (right-sized instances)
- Flexibility (add/remove replicas)

**Domain:** High-Performing Architectures (24%)

---

### Question 4
Event-driven image processing runs sporadically (1-2 hours/day). Currently uses EC2 t3.medium 24/7. What's the most cost-effective solution?

A. Downsize to t3.micro
B. Use Spot Instances
C. Migrate to Lambda functions
D. Use Reserved Instances

**Answer: C**

**Explanation:**
**Lambda** is ideal for sporadic, event-driven workloads:
- **Pay only for execution time** (1-2 hours/day)
- No cost when idle
- Automatic scaling
- No server management

Cost comparison:
- EC2 t3.medium 24/7: ~$30/month
- Lambda (1-2 hours/day): ~$2-5/month
- **Savings: 83-93%**

Lambda is best when:
- Workload is intermittent
- Duration under 15 minutes per invocation
- Predictable resource needs
- Event-driven triggers (S3, SQS, etc.)

**Domain:** Cost-Optimized Architectures (20%)

---

### Question 5
Which combination of techniques provides comprehensive cost optimization? (Choose THREE)

A. AWS Budgets with alerts
B. Compute Optimizer recommendations
C. S3 lifecycle policies
D. Ignoring usage patterns
E. Reserved capacity for base workload

**Answer: A, B, C, E**

**Explanation:**
**Comprehensive cost optimization requires:**
1. **Monitoring** (A): AWS Budgets, Cost Explorer, CloudWatch alarms
2. **Right-sizing** (B): Compute Optimizer, regular reviews
3. **Storage optimization** (C): S3 lifecycle, Intelligent-Tiering
4. **Commitment discounts** (E): RIs, Savings Plans for baseline
5. **Architecture**: Lambda, managed services, Auto Scaling
6. **Governance**: Tagging, automated policies

Option D (ignoring patterns) is incorrect - usage analysis is critical for optimization.

**Well-Architected Framework** - Cost Optimization Pillar includes all of these.

**Domain:** Cost-Optimized Architectures (20%)

---

### Question 6
Log files must be: accessed frequently (30 days), occasionally (30-90 days), compliance archive (7 years). What S3 strategy minimizes cost?

A. All in S3 Standard
B. Standard → Standard-IA → Glacier Flexible → Deep Archive
C. All in S3 Intelligent-Tiering
D. Standard → One Zone-IA → Glacier

**Answer: B**

**Explanation:**
**Optimized lifecycle policy:**
- **Days 0-30**: S3 Standard (frequent access)
- **Days 30-90**: S3 Standard-IA (occasional access)
- **Days 90-365**: S3 Glacier Flexible (compliance, moderate retrieval)
- **Days 365+**: S3 Glacier Deep Archive (long-term, 12-hour retrieval)

Cost (10TB over 7 years):
- Option A (all Standard): $1,932/month
- **Option B (lifecycle)**: $150/month (92% savings)

Storage costs per GB:
- Standard: $0.023
- Standard-IA: $0.0125
- Glacier Flexible: $0.0036
- Deep Archive: $0.00099

**Domain:** Cost-Optimized Architectures (20%)

---

### Question 7
A workload uses EC2, Fargate, and Lambda. Which commitment type provides coverage across all three?

A. EC2 Reserved Instances
B. EC2 Instance Savings Plan
C. Compute Savings Plan
D. RDS Reserved Instances

**Answer: C**

**Explanation:**
**Compute Savings Plan** covers:
- ✓ **EC2** (all families, sizes, regions, OS)
- ✓ **Fargate** (ECS and EKS)
- ✓ **Lambda** (duration charges)

Coverage comparison:
- EC2 Reserved Instances: EC2 only (specific type)
- EC2 Instance Savings Plan: EC2 within instance family
- **Compute Savings Plan**: EC2 + Fargate + Lambda ✓
- RDS Reserved Instances: RDS only

For modern, cloud-native architectures using multiple compute services, **Compute Savings Plan** provides optimal flexibility and savings (up to 66%).

**Domain:** Cost-Optimized Architectures (20%)

---

### Question 8
Auto Scaling group needs instances immediately but cost-optimized. What's the best instance mix?

A. 100% On-Demand
B. 100% Spot
C. Base: Reserved, Variable: On-Demand + Spot
D. Only Reserved Instances

**Answer: C**

**Explanation:**
**Optimal Auto Scaling strategy:**
- **Base capacity (40-60%)**: Reserved Instances or Savings Plans
  - Always running, predictable
  - 60-72% cost savings
- **Variable capacity (20-30%)**: On-Demand
  - Guaranteed availability
  - Immediate launch
  - Handle unexpected spikes
- **Burst capacity (0-40%)**: Spot Instances
  - 70-90% savings
  - Fault-tolerant workload
  - Diversified instance types

Configuration:
```
Auto Scaling Mixed Instances Policy:
- On-Demand base: 2 instances minimum
- On-Demand percentage above base: 20%
- Spot instance types: 3-5 diversified types
```

**Domain:** High-Performing Architectures (24%)

---

### Question 9
Which metric indicates you should purchase MORE Reserved Instances?

A. High RI utilization (95%+) and low coverage (30%)
B. Low RI utilization (40%) and high coverage (90%)
C. High utilization (95%) and high coverage (90%)
D. Low utilization (40%) and low coverage (30%)

**Answer: A**

**Explanation:**
**Coverage vs Utilization:**
- **Coverage**: % of instances covered by RIs
- **Utilization**: % of purchased RIs actually used

**Interpretation:**
- Option A: High utilization + low coverage = **Buy more RIs** ✓
  - Current RIs fully used
  - Many On-Demand instances (opportunity for savings)

- Option B: Low utilization + high coverage = **Reduce RIs**
  - Wasted RI capacity
  - Too many RIs purchased

- Option C: Optimal state (well-balanced)
- Option D: Needs analysis (either buy more or usage changed)

**Target metrics:** 90%+ utilization, 70-80% coverage

**Domain:** Cost-Optimized Architectures (20%)

---

### Question 10 (Comprehensive Scenario)
Design the most cost-effective architecture for:
- Web tier: 24/7, traffic varies 2x daily
- API tier: Containerized microservices, stable load
- Batch processing: Runs 2AM-4AM daily
- Database: PostgreSQL, read-heavy
- Storage: User uploads, frequently accessed for 30 days then rarely

What combination optimizes cost?

A. All On-Demand EC2 + RDS + S3 Standard
B. Web: Reserved + Spot scaling; API: Fargate with Compute SP; Batch: Lambda; DB: RDS RI + replicas; Storage: S3 lifecycle
C. All Spot Instances + DynamoDB + S3 Glacier
D. All Reserved Instances + RDS Multi-AZ + S3 Standard

**Answer: B**

**Explanation:**
**Comprehensive optimization:**

**Web Tier:**
- Base: Reserved Instances (minimum capacity, 72% savings)
- Scaling: Spot (70% discount) + On-Demand fallback (reliability)

**API Tier:**
- Fargate containers (no server management)
- Compute Savings Plan (66% savings, covers Fargate)

**Batch Processing:**
- **Lambda** (perfect for scheduled 2-hour workload)
- Pay only for execution time: $5/month vs $30/month EC2

**Database:**
- Primary: RDS Reserved Instance Multi-AZ (HA + 60% savings)
- Read Replicas: Handle read traffic (performance + cost)

**Storage:**
- S3 lifecycle: Standard (0-30 days) → Standard-IA → Glacier
- 80% storage cost reduction

**Total savings: 60-70% vs all On-Demand**

This is the Well-Architected approach combining all Labs 21-24 techniques!

**Domain:** Cost-Optimized Architectures (20%) + All Pillars

---

## Comprehensive Cost Optimization Checklist

Use this for exam scenarios:

### Monitoring & Governance
- [ ] AWS Budgets with forecasted alerts
- [ ] Cost allocation tags
- [ ] CloudWatch billing alarms
- [ ] Regular Cost Explorer reviews

### Compute Optimization
- [ ] Compute Optimizer recommendations implemented
- [ ] Right-sized instances
- [ ] Reserved capacity for baseline
- [ ] Spot instances for fault-tolerant workloads
- [ ] Lambda for event-driven/intermittent workloads
- [ ] Auto Scaling for variable demand

### Storage Optimization
- [ ] S3 lifecycle policies
- [ ] S3 Intelligent-Tiering for unknown patterns
- [ ] Appropriate storage class selection
- [ ] CloudFront for static content
- [ ] EBS volume optimization

### Database Optimization
- [ ] RDS Reserved Instances
- [ ] Read replicas for read-heavy workloads
- [ ] Right-sized database instances
- [ ] DynamoDB on-demand for variable workloads
- [ ] Automated backups with appropriate retention

### Network Optimization
- [ ] CloudFront CDN
- [ ] VPC endpoints for AWS services
- [ ] Data transfer optimization

## Score Interpretation

- **9-10 correct:** Excellent! Ready for SAA-C03 cost optimization questions
- **7-8 correct:** Very good, review architectural combinations
- **5-6 correct:** Good foundation, practice more scenarios
- **Below 5:** Review all Labs 21-25 thoroughly

## Key Topics Covered

1. Multi-tier architecture cost optimization
2. Combining Reserved, On-Demand, and Spot
3. Service selection (EC2 vs Lambda vs Fargate)
4. Database optimization strategies
5. Storage lifecycle management
6. CDN and caching strategies
7. Monitoring and governance
8. Well-Architected Framework
9. Utilization vs coverage metrics
10. Real-world scenario analysis

## Final Exam Preparation

These questions represent the complexity of SAA-C03 exam questions. Focus on:
- **Scenario-based thinking** (not just single-service knowledge)
- **Trade-offs** between cost, performance, availability
- **Combining multiple techniques** for optimal solutions
- **Well-Architected Framework** principles

You're now prepared for comprehensive cost optimization scenarios on the SAA-C03 exam!
