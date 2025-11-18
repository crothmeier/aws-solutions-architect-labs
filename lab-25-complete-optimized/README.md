# Lab 25: Complete Multi-Tier Application with Full Cost Optimization

**Difficulty:** Expert
**Estimated Time:** 180 minutes (3 hours)
**Cost:** ~$20-30/month (fully optimized)

## Objectives

1. Deploy a complete 3-tier web application
2. Implement ALL cost optimization techniques from Labs 21-24
3. Use Auto Scaling, Spot Instances, and Reserved capacity
4. Configure S3 lifecycle policies and CloudFront caching
5. Deploy RDS with read replicas and Multi-AZ
6. Use DynamoDB with on-demand capacity
7. Implement Lambda for serverless processing
8. Complete AWS Well-Architected Framework cost optimization review
9. Prepare comprehensive exam scenario
10. Document full cost optimization journey

## Architecture

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    Complete Optimized Architecture                      │
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐ │
│  │  CloudFront CDN (Edge Caching)                                    │ │
│  │  • Static content caching                                         │ │
│  │  • Reduce origin requests by 80%                                  │ │
│  │  • Cost: ~$1/month                                                │ │
│  └────────────────────────┬──────────────────────────────────────────┘ │
│                           │                                             │
│  ┌────────────────────────▼──────────────────────────────────────────┐ │
│  │  S3 + Lifecycle Policies                                          │ │
│  │  • Standard (0-30 days)                                           │ │
│  │  • IA (30-90 days)                                                │ │
│  │  • Glacier (90+ days)                                             │ │
│  │  • Intelligent-Tiering for unknown patterns                       │ │
│  │  • Cost: ~$2/month (vs $10 without optimization)                  │ │
│  └───────────────────────────────────────────────────────────────────┘ │
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐ │
│  │  Application Load Balancer                                        │ │
│  │  • Health checks                                                  │ │
│  │  • SSL termination                                                │ │
│  │  • Cost: ~$20/month                                               │ │
│  └────────────────────────┬──────────────────────────────────────────┘ │
│                           │                                             │
│  ┌────────────────────────▼──────────────────────────────────────────┐ │
│  │  Auto Scaling Group (Web Tier)                                    │ │
│  │  ┌──────────────────┐  ┌──────────────────┐                      │ │
│  │  │ Reserved         │  │ Spot Instances   │                      │ │
│  │  │ Instances (Base) │  │ (Burst capacity) │                      │ │
│  │  │ 2x t3.medium     │  │ 0-5x t3.medium   │                      │ │
│  │  │ 3-yr RI: $30/mo  │  │ 70% discount     │                      │ │
│  │  └──────────────────┘  └──────────────────┘                      │ │
│  │  • Right-sized with Compute Optimizer                             │ │
│  │  • Cost: $30-45/month (vs $100+ on-demand)                        │ │
│  └────────────────────────┬──────────────────────────────────────────┘ │
│                           │                                             │
│  ┌────────────────────────▼──────────────────────────────────────────┐ │
│  │  Application Tier                                                  │ │
│  │  ┌────────────────────────────────────────────────────────────┐  │ │
│  │  │ Lambda Functions (Event-driven)                            │  │ │
│  │  │ • Image processing, notifications                          │  │
│  │  │ • Serverless - pay per invocation                          │  │
│  │  │ • Cost: ~$2/month (vs $50 for always-on EC2)               │  │
│  │  └────────────────────────────────────────────────────────────┘  │ │
│  │  ┌────────────────────────────────────────────────────────────┐  │ │
│  │  │ ECS Fargate (Containers)                                   │  │
│  │  │ • API services                                             │  │
│  │  │ • Compute Savings Plan coverage                            │  │
│  │  │ • Cost: ~$25/month                                         │  │
│  │  └────────────────────────────────────────────────────────────┘  │ │
│  └────────────────────────┬──────────────────────────────────────────┘ │
│                           │                                             │
│  ┌────────────────────────▼──────────────────────────────────────────┐ │
│  │  Data Tier                                                         │ │
│  │  ┌────────────────────────────────────────────────────────────┐  │ │
│  │  │ RDS (PostgreSQL)                                           │  │
│  │  │ • Reserved Instance: db.t3.medium (3-yr)                   │  │
│  │  │ • Multi-AZ for HA                                          │  │
│  │  │ • Read replica for read-heavy workloads                    │  │
│  │  │ • Automated backups with retention policies                │  │
│  │  │ • Cost: ~$45/month (vs $150 on-demand Multi-AZ)            │  │
│  │  └────────────────────────────────────────────────────────────┘  │ │
│  │  ┌────────────────────────────────────────────────────────────┐  │ │
│  │  │ DynamoDB                                                   │  │
│  │  │ • On-demand capacity mode                                  │  │
│  │  │ • Pay per request (unpredictable traffic)                  │  │
│  │  │ • Auto-scaling for provisioned mode option                 │  │
│  │  │ • Cost: ~$5/month (vs $30 over-provisioned)                │  │
│  │  └────────────────────────────────────────────────────────────┘  │ │
│  │  ┌────────────────────────────────────────────────────────────┐  │ │
│  │  │ ElastiCache (Redis)                                        │  │
│  │  │ • Reserved Node: cache.t3.micro (1-yr)                     │  │
│  │  │ • Cost: ~$12/month (vs $18 on-demand)                      │  │
│  │  └────────────────────────────────────────────────────────────┘  │ │
│  └────────────────────────────────────────────────────────────────────┘ │
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐ │
│  │  Cost Monitoring & Governance (From Lab 21)                       │ │
│  │  • AWS Budgets: $150/month alert                                  │ │
│  │  • Cost Explorer: Daily monitoring                                │ │
│  │  • CloudWatch billing alarms                                      │ │
│  │  • Cost allocation tags: Environment, Project, Team               │ │
│  │  • Weekly cost reports via Lambda                                 │ │
│  │  • Cost: ~$3/month                                                │ │
│  └───────────────────────────────────────────────────────────────────┘ │
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐ │
│  │  TOTAL MONTHLY COST COMPARISON                                    │ │
│  │                                                                    │ │
│  │  Before Optimization:  ~$500/month                                │ │
│  │  After Optimization:   ~$145/month                                │ │
│  │                                                                    │ │
│  │  TOTAL SAVINGS:        $355/month (71% reduction)                 │ │
│  │  Annual Savings:       $4,260/year                                │ │
│  └───────────────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────────────┘
```

## Cost Optimization Techniques Applied

### From Lab 21: Cost Monitoring
- [x] AWS Budgets with multi-threshold alerts
- [x] Cost allocation tags for all resources
- [x] CloudWatch billing alarms
- [x] Daily/weekly cost reports via Lambda
- [x] Cost Explorer analysis and forecasting

### From Lab 22: Right-Sizing
- [x] Compute Optimizer recommendations implemented
- [x] EC2 instances right-sized (t3.2xlarge → t3.medium)
- [x] CloudWatch agent for memory metrics
- [x] Performance monitoring post-optimization

### From Lab 23: S3 Optimization
- [x] S3 lifecycle policies (Standard → IA → Glacier)
- [x] S3 Intelligent-Tiering for unknown patterns
- [x] CloudFront CDN for static content
- [x] S3 Storage Class Analysis enabled

### From Lab 24: Reserved Capacity
- [x] 3-year Reserved Instances for base capacity (EC2, RDS)
- [x] Compute Savings Plan for Fargate workloads
- [x] Spot Instances for burst capacity (70% savings)
- [x] Coverage and utilization monitoring

### Additional Optimizations
- [x] DynamoDB on-demand for variable workloads
- [x] Lambda for event-driven processing (serverless)
- [x] RDS read replicas instead of larger primary
- [x] ElastiCache reserved nodes
- [x] Auto Scaling for dynamic capacity
- [x] Multi-AZ only where necessary (HA requirements)

## Deployment

```bash
cd lab-25-complete-optimized

# Deploy full stack
./scripts/deploy.sh

# This will:
# 1. Create VPC and networking
# 2. Deploy RDS with Multi-AZ
# 3. Create DynamoDB tables
# 4. Deploy ECS Fargate services
# 5. Configure Auto Scaling groups
# 6. Set up S3 buckets with lifecycle policies
# 7. Create CloudFront distribution
# 8. Deploy Lambda functions
# 9. Configure monitoring and alerting
# 10. Apply all cost optimization settings
```

## Testing

```bash
./scripts/test.sh
# Validates all components and cost optimization settings
```

## Cost Analysis

```bash
python3 cost-calculator/estimate.py
# Detailed breakdown of costs before/after optimization
```

## Well-Architected Framework Review

This lab implements all 5 pillars with focus on Cost Optimization:

1. **Operational Excellence**
   - Automated deployments with IaC
   - Monitoring and alerting
   - Regular cost reviews

2. **Security**
   - IAM roles and policies
   - VPC security groups
   - Encryption at rest and in transit

3. **Reliability**
   - Multi-AZ deployment
   - Auto Scaling
   - Automated backups

4. **Performance Efficiency**
   - Right-sized instances
   - CloudFront CDN
   - ElastiCache for performance

5. **Cost Optimization**
   - All techniques from Labs 21-24
   - Continuous monitoring
   - Regular reviews and adjustments

## Practice Questions

See `exam-questions/questions.md` for 10 comprehensive SAA-C03 exam questions covering all cost optimization topics.

## Cleanup

```bash
./scripts/cleanup.sh
```

## Additional Resources

- [AWS Well-Architected Framework](https://aws.amazon.com/architecture/well-architected/)
- [Cost Optimization Pillar](https://docs.aws.amazon.com/wellarchitected/latest/cost-optimization-pillar/welcome.html)
- [AWS Cost Management](https://aws.amazon.com/aws-cost-management/)

## Final Exam Preparation

This lab represents a comprehensive cost optimization scenario typical of SAA-C03 exam questions. Study the:
- Decision-making process
- Trade-offs between cost and performance
- When to use each optimization technique
- How to combine multiple strategies
