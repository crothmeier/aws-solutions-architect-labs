# Lab 10: EC2 Spot Instances and Mixed Instance Types

**Difficulty:** Advanced
**Estimated Time:** 90 minutes
**Cost:** ~$0.30/hour (with Spot)

## Objectives

By completing this lab, you will:

1. Understand EC2 Spot Instance pricing and interruption handling
2. Deploy Spot Instances using Spot Fleet
3. Create mixed instance Auto Scaling Groups (On-Demand + Spot)
4. Implement Spot Instance interruption handling
5. Compare costs: On-Demand vs Reserved vs Spot
6. Configure instance diversification for high availability
7. Understand capacity-optimized allocation strategies

## Architecture Diagram

```
┌──────────────────────────────────────────────────────────────────┐
│                    VPC (10.0.0.0/16)                             │
│                                                                  │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │          Auto Scaling Group (Mixed Instances)              │ │
│  │          Base: 2 On-Demand, Above: 100% Spot              │ │
│  │          Min: 2, Max: 10, Desired: 4                      │ │
│  │                                                            │ │
│  │  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐   │ │
│  │  │   On-Demand  │  │   On-Demand  │  │  Spot (70%   │   │ │
│  │  │   t3.medium  │  │   t3.medium  │  │   savings)   │   │ │
│  │  │  Base Capacity│  │ Base Capacity│  │   t3.large   │   │ │
│  │  └──────────────┘  └──────────────┘  └──────────────┘   │ │
│  │                                                            │ │
│  │  ┌──────────────┐                                         │ │
│  │  │  Spot (70%   │  Instance Types Pool:                  │ │
│  │  │   savings)   │  - t3.medium, t3.large                 │ │
│  │  │  t3a.medium  │  - t3a.medium, t3a.large               │ │
│  │  └──────────────┘  - m5.large                            │ │
│  │                                                            │ │
│  │  Allocation Strategy: capacity-optimized                  │ │
│  │  Interruption Behavior: terminate                         │ │
│  └────────────────────────────────────────────────────────────┘ │
│                                                                  │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │         Application Load Balancer                          │ │
│  │         - Health checks instances                          │ │
│  │         - Drains connections on interruption               │ │
│  └────────────────────────────────────────────────────────────┘ │
│                                                                  │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │         CloudWatch Metrics & EventBridge                   │ │
│  │         - Spot interruption warnings (2 min notice)        │ │
│  │         - Graceful shutdown triggers                       │ │
│  └────────────────────────────────────────────────────────────┘ │
└──────────────────────────────────────────────────────────────────┘
```

## Key Concepts

### EC2 Spot Instances

**What are Spot Instances?**
- Unused EC2 capacity at up to 90% discount
- Can be interrupted with 2-minute warning
- Price varies based on supply/demand

**Best For:**
- Fault-tolerant applications
- Flexible start/end times
- Batch processing
- CI/CD workloads
- Big data analysis

**NOT Recommended For:**
- Databases (stateful)
- Long-running critical workloads
- Applications that can't handle interruptions

### Spot Fleet

**Features:**
- Launch and maintain target capacity
- Mix of instance types
- Mix of Spot and On-Demand
- Automatic replacement on interruption

**Allocation Strategies:**
- **lowest-price:** Cheapest pools
- **diversified:** Spread across pools
- **capacity-optimized:** Most available capacity (recommended)
- **capacity-optimized-prioritized:** Capacity + priority

### Mixed Instance Groups (Auto Scaling)

**Configuration:**
- **Base capacity:** Fulfilled by On-Demand
- **Above base:** Percentage of Spot vs On-Demand
- **Instance types:** Multiple types for diversification

**Example:**
- Base: 2 On-Demand instances
- Total desired: 6 instances
- Above base: 100% Spot
- Result: 2 On-Demand + 4 Spot

### Spot Interruption Handling

**Two-Minute Warning:**
- EC2 Spot Instance Interruption Notice
- CloudWatch Events / EventBridge
- Time to gracefully shutdown

**Best Practices:**
- Checkpoint progress regularly
- Use ELB connection draining
- Implement retry logic
- Store state externally (S3, DynamoDB)

## Prerequisites

- AWS Account
- AWS CLI configured
- Understanding of EC2 and Auto Scaling

## Deployment Options

### Option 1: CloudFormation

```bash
cd lab-10-spot-instances

# Deploy mixed instance ASG
aws cloudformation create-stack \
  --stack-name lab10-spot-instances \
  --template-body file://cloudformation/template.yaml \
  --parameters ParameterKey=EnvironmentName,ParameterValue=Lab10 \
  --capabilities CAPABILITY_IAM \
  --region us-east-1

# Wait for completion
aws cloudformation wait stack-create-complete \
  --stack-name lab10-spot-instances \
  --region us-east-1
```

### Option 2: Terraform

```bash
cd lab-10-spot-instances/terraform

terraform init
terraform plan
terraform apply -auto-approve
```

### Option 3: Automated Script

```bash
cd lab-10-spot-instances
./scripts/deploy.sh
```

## Testing & Validation

```bash
# Run tests
./scripts/test.sh

# Expected:
# ✓ Mixed instance ASG created
# ✓ On-Demand base capacity met
# ✓ Spot instances launched
# ✓ Multiple instance types in use
# ✓ Instances registered with ALB
# ✓ CloudWatch alarms configured
```

## Monitor Spot Instance Savings

```bash
# Get current instance mix
ASG_NAME="Lab10-Mixed-ASG"

# View instance types and lifecycle
aws autoscaling describe-auto-scaling-groups \
  --auto-scaling-group-names $ASG_NAME \
  --query 'AutoScalingGroups[0].Instances[].[InstanceId,InstanceType,LifecycleState,AvailabilityZone]' \
  --output table

# Check On-Demand vs Spot
aws ec2 describe-instances \
  --filters "Name=tag:aws:autoscaling:groupName,Values=$ASG_NAME" \
  --query 'Reservations[].Instances[].[InstanceId,InstanceType,InstanceLifecycle,SpotInstanceRequestId]' \
  --output table

# Calculate savings
python3 cost-calculator/estimate.py
```

## Spot Interruption Simulation

```bash
# Create EventBridge rule for interruption warnings
cat > spot-interruption-handler.sh <<'EOF'
#!/bin/bash
# Handle Spot interruption gracefully
echo "Spot interruption warning received!"
# Drain connections (if using load balancer)
# Save state to S3/DynamoDB
# Graceful shutdown
EOF

# Test interruption handling (simulated)
# In production, this triggers automatically via EventBridge
```

## Cost Comparison

```bash
python3 cost-calculator/estimate.py

# Example output:
# On-Demand Only (4x t3.medium):     $121.94/month
# Reserved Instances (1-year):       $ 84.68/month (30% savings)
# Mixed (2 On-Demand + 2 Spot):      $ 73.55/month (40% savings)
# Spot Only (4x t3.medium):          $ 36.58/month (70% savings)
```

## Best Practices

### 1. Diversify Instance Types

```yaml
InstanceTypes:
  - t3.medium
  - t3.large
  - t3a.medium  # AMD variant
  - t3a.large
  - m5.large
```

### 2. Use Capacity-Optimized Strategy

```yaml
SpotAllocationStrategy: capacity-optimized
```

### 3. Set Appropriate Base Capacity

```yaml
BaseCapacity: 2  # Critical baseline on On-Demand
AboveBasePercentageOnDemand: 0  # Rest on Spot
```

### 4. Implement Checkpointing

- Save progress frequently
- Use stateless architecture where possible
- Store state in DynamoDB/S3

### 5. Monitor and Alert

- Set up CloudWatch alarms
- Monitor Spot interruption rate
- Track cost savings

## Cleanup

```bash
# Option 1: Automated
./scripts/cleanup.sh

# Option 2: Manual
aws cloudformation delete-stack --stack-name lab10-spot-instances

# Option 3: Terraform
cd terraform && terraform destroy -auto-approve
```

## Common Issues & Troubleshooting

### Issue: Spot instances frequently interrupted
**Solution:**
- Use capacity-optimized allocation strategy
- Diversify across more instance types
- Choose less popular instance types

### Issue: Unable to launch Spot instances
**Solution:**
- Check Spot capacity availability in region/AZ
- Diversify instance types and AZs
- Increase bid price (if using max price)

### Issue: Application fails on interruption
**Solution:**
- Implement graceful shutdown handling
- Use EventBridge for interruption notices
- Design for fault tolerance

## Key Takeaways for SAA-C03 Exam

1. **Spot Pricing:**
   - Up to 90% savings vs On-Demand
   - Market-driven pricing
   - Can be interrupted with 2-min notice

2. **When to Use Spot:**
   - Stateless applications
   - Fault-tolerant workloads
   - Batch processing
   - CI/CD pipelines
   - Not for databases or critical stateful apps

3. **Interruption Handling:**
   - 2-minute warning via CloudWatch Events
   - Hibernate, stop, or terminate behavior
   - Connection draining with load balancers

4. **Allocation Strategies:**
   - **capacity-optimized:** Recommended for most
   - **lowest-price:** Cost-focused (higher interruption risk)
   - **diversified:** Spread across pools

5. **Mixed Instance Groups:**
   - Base capacity on On-Demand (reliability)
   - Above base on Spot (cost savings)
   - Best of both worlds

6. **Cost Optimization:**
   - Spot: 70-90% savings
   - Reserved: 40-60% savings
   - Savings Plans: Flexible commitments
   - Right-sizing: Match resources to needs

## Advanced Scenarios

### Scenario 1: Batch Processing
- 100% Spot instances
- Save results to S3 frequently
- Retry on interruption

### Scenario 2: Web Application
- Base capacity: 2 On-Demand
- Scale with Spot instances
- Graceful degradation on interruptions

### Scenario 3: CI/CD Pipelines
- Use Spot for build agents
- Cache dependencies
- Restart jobs on interruption

## Next Steps

- **Production:** Implement Spot in production workloads
- **Advanced:** Spot Fleet with Lambda for custom logic
- **Monitoring:** Set up comprehensive Spot analytics

## Additional Resources

- [EC2 Spot Instances](https://aws.amazon.com/ec2/spot/)
- [Spot Best Practices](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/spot-best-practices.html)
- [Spot Instance Interruptions](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/spot-interruptions.html)
- [Mixed Instance Groups](https://docs.aws.amazon.com/autoscaling/ec2/userguide/ec2-auto-scaling-mixed-instances-groups.html)

## Practice Questions

See `exam-questions/questions.md` for 10 SAA-C03 practice questions.
