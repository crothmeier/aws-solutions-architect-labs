# Lab 22: Right-Sizing EC2 with AWS Compute Optimizer

**Difficulty:** Intermediate
**Estimated Time:** 90 minutes
**Cost:** ~$5-10 (for running instances during analysis period)

## Objectives

By completing this lab, you will:

1. Deploy various EC2 instance types with different workload patterns
2. Enable and configure AWS Compute Optimizer
3. Generate CloudWatch metrics for instance utilization
4. Analyze right-sizing recommendations from Compute Optimizer
5. Implement cost-optimized instance changes based on recommendations
6. Compare costs before and after right-sizing
7. Understand CPU, memory, and network utilization patterns
8. Learn when to upsize vs downsize instances

## Architecture Diagram

```
┌────────────────────────────────────────────────────────────────────────┐
│                          AWS Account                                   │
│                                                                        │
│  ┌──────────────────────────────────────────────────────────────────┐ │
│  │                    VPC (10.0.0.0/16)                             │ │
│  │                                                                  │ │
│  │  ┌────────────────────────────────────────────────────────────┐ │ │
│  │  │              EC2 Instances (Before Optimization)            │ │ │
│  │  │                                                             │ │ │
│  │  │  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐    │ │ │
│  │  │  │ Over-        │  │ Under-       │  │ Right-       │    │ │ │
│  │  │  │ Provisioned  │  │ Provisioned  │  │ Sized        │    │ │ │
│  │  │  │              │  │              │  │              │    │ │ │
│  │  │  │ t3.2xlarge   │  │ t3.micro     │  │ t3.medium    │    │ │ │
│  │  │  │ CPU: 5-10%   │  │ CPU: 95-100% │  │ CPU: 50-70%  │    │ │ │
│  │  │  │ Memory: 10%  │  │ Memory: 90%  │  │ Memory: 60%  │    │ │ │
│  │  │  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘    │ │ │
│  │  │         │                  │                  │            │ │ │
│  │  │         └──────────────────┼──────────────────┘            │ │ │
│  │  │                            │                               │ │ │
│  │  └────────────────────────────┼───────────────────────────────┘ │ │
│  │                               │                                 │ │
│  │                               ▼                                 │ │
│  │  ┌─────────────────────────────────────────────────────────────┐│ │
│  │  │              CloudWatch Agent & Metrics                      ││ │
│  │  │  • CPU Utilization                                          ││ │
│  │  │  • Memory Utilization                                       ││ │
│  │  │  • Network In/Out                                           ││ │
│  │  │  • Disk I/O                                                 ││ │
│  │  │  • Custom Application Metrics                               ││ │
│  │  └────────────────────────┬────────────────────────────────────┘│ │
│  └───────────────────────────┼──────────────────────────────────────┘ │
│                              │                                        │
│  ┌───────────────────────────▼──────────────────────────────────────┐ │
│  │            AWS Compute Optimizer                                 │ │
│  │  • Analyzes 14 days of CloudWatch metrics                       │ │
│  │  • Machine learning-based recommendations                       │ │
│  │  • Considers workload patterns and characteristics              │ │
│  │  • Provides performance risk assessment                         │ │
│  │  └──────────────────────┬───────────────────────────────────────┘ │
│                            │                                          │
│  ┌─────────────────────────▼────────────────────────────────────┐   │
│  │              Recommendations Dashboard                        │   │
│  │                                                               │   │
│  │  Instance 1: t3.2xlarge → t3.medium                          │   │
│  │    Savings: $180/month (75% reduction)                        │   │
│  │    Risk: Very Low                                            │   │
│  │                                                               │   │
│  │  Instance 2: t3.micro → t3.small                             │   │
│  │    Additional Cost: $8/month                                  │   │
│  │    Risk: High (current bottleneck)                           │   │
│  │                                                               │   │
│  │  Instance 3: t3.medium → No change                           │   │
│  │    Status: Optimized                                         │   │
│  └───────────────────────────────────────────────────────────────┘   │
│                                                                       │
│  ┌──────────────────────────────────────────────────────────────┐   │
│  │         After Optimization (Implemented)                      │   │
│  │                                                               │   │
│  │  ✓ Instance 1: t3.medium  (downsized)                        │   │
│  │  ✓ Instance 2: t3.small   (upsized)                          │   │
│  │  ✓ Instance 3: t3.medium  (no change)                        │   │
│  │                                                               │   │
│  │  Total Savings: $172/month (60% reduction)                   │   │
│  │  Performance: Maintained or improved                          │   │
│  └──────────────────────────────────────────────────────────────┘   │
└────────────────────────────────────────────────────────────────────────┘
```

## Key Concepts

### AWS Compute Optimizer
- Machine learning service that analyzes CloudWatch metrics
- Provides EC2, Auto Scaling group, EBS volume, and Lambda recommendations
- Requires **14 days of metrics** for accurate recommendations
- **Free service** (only pay for underlying resources)
- Considers workload patterns, utilization, and performance

### Right-Sizing Strategies
1. **Downsize**: Reduce instance size when over-provisioned (save costs)
2. **Upsize**: Increase instance size when under-provisioned (improve performance)
3. **Change Family**: Move to different instance family (e.g., compute to memory optimized)
4. **No Change**: Instance is already optimized

### CloudWatch Metrics for Right-Sizing
- **CPU Utilization**: Target 40-70% for general workloads
- **Memory Utilization**: Requires CloudWatch agent
- **Network I/O**: Identify network-bound workloads
- **Disk I/O**: Identify storage-bound workloads
- **Custom Metrics**: Application-specific performance indicators

### Performance Risk
- **Very Low**: Safe to implement, minimal performance impact
- **Low**: Low risk, monitor after implementation
- **Medium**: Moderate risk, test before production
- **High**: Significant risk, careful evaluation needed

## Prerequisites

- AWS Account with EC2 and Compute Optimizer access
- AWS CLI configured
- Understanding of EC2 instance types
- Basic knowledge of CloudWatch metrics

## Deployment Options

### Option 1: CloudFormation (Recommended)

```bash
cd lab-22-rightsizing-ec2

# Deploy infrastructure
aws cloudformation create-stack \
  --stack-name lab22-rightsizing-ec2 \
  --template-body file://cloudformation/template.yaml \
  --capabilities CAPABILITY_IAM \
  --region us-east-1

# Wait for completion
aws cloudformation wait stack-create-complete \
  --stack-name lab22-rightsizing-ec2 \
  --region us-east-1

# Generate load on instances for metrics
./scripts/generate-load.sh
```

### Option 2: Terraform

```bash
cd lab-22-rightsizing-ec2/terraform

terraform init
terraform plan
terraform apply -auto-approve

# Generate load
../scripts/generate-load.sh
```

### Option 3: Automated Script

```bash
cd lab-22-rightsizing-ec2
./scripts/deploy.sh
```

## Lab Workflow

### Phase 1: Initial Deployment (Day 1)
1. Deploy 3 EC2 instances with different sizes
2. Install CloudWatch agent on all instances
3. Start workload generators to create utilization patterns
4. Enable AWS Compute Optimizer

### Phase 2: Data Collection (Days 1-14)
1. Let instances run with simulated workloads
2. CloudWatch collects metrics every 5 minutes
3. Compute Optimizer analyzes patterns
4. Wait minimum 14 days for recommendations

### Phase 3: Analysis (Day 15+)
1. Review Compute Optimizer recommendations
2. Analyze cost savings and performance risks
3. Export recommendations to CSV
4. Create optimization plan

### Phase 4: Implementation (Day 16)
1. Stop instances
2. Change instance types based on recommendations
3. Start instances
4. Verify performance
5. Monitor for 7 days post-change

### Phase 5: Validation (Day 23)
1. Compare costs before and after
2. Verify performance maintained or improved
3. Document savings and lessons learned

## Testing & Validation

```bash
# Run validation tests
./scripts/test.sh

# Expected validations:
# ✓ EC2 instances deployed
# ✓ CloudWatch agent installed and running
# ✓ Metrics being published to CloudWatch
# ✓ Compute Optimizer enabled
# ✓ IAM roles configured correctly
# ✓ Workload generators running
```

## Manual Verification Steps

1. **Check Compute Optimizer Status**
   ```bash
   aws compute-optimizer get-enrollment-status
   ```

2. **View EC2 Recommendations** (after 14 days)
   ```bash
   aws compute-optimizer get-ec2-instance-recommendations \
     --region us-east-1
   ```

3. **Export Recommendations**
   ```bash
   aws compute-optimizer export-ec2-instance-recommendations \
     --s3-destination-config bucket=my-recommendations-bucket,keyPrefix=compute-optimizer/ \
     --region us-east-1
   ```

4. **Check CloudWatch Metrics**
   ```bash
   aws cloudwatch get-metric-statistics \
     --namespace AWS/EC2 \
     --metric-name CPUUtilization \
     --dimensions Name=InstanceId,Value=<instance-id> \
     --start-time $(date -u -d '1 hour ago' +%Y-%m-%dT%H:%M:%S) \
     --end-time $(date -u +%Y-%m-%dT%H:%M:%S) \
     --period 300 \
     --statistics Average
   ```

## Cost Estimation

```bash
# Run cost calculator
python3 cost-calculator/estimate.py

# Expected costs:
# Before optimization: ~$240/month
#   - t3.2xlarge: $180/month
#   - t3.micro:   $8/month
#   - t3.medium:  $52/month
#
# After optimization: ~$68/month
#   - t3.medium:  $52/month
#   - t3.small:   $16/month
#   - t3.medium:  $52/month (but only 1 instance)
#
# Total savings: $172/month (72% reduction)
```

## Cost Optimization Example Results

Based on typical patterns:

| Instance | Before | CPU | Memory | Recommendation | After | Savings |
|----------|--------|-----|--------|----------------|-------|---------|
| Web-1    | t3.2xlarge | 8% | 12% | Downsize | t3.medium | $128/mo |
| App-1    | t3.micro | 98% | 95% | Upsize | t3.small | -$8/mo |
| DB-1     | t3.medium | 65% | 70% | Optimized | t3.medium | $0 |
| **Total** | | | | | | **$120/mo** |

## Cleanup

```bash
# Automated cleanup
./scripts/cleanup.sh

# Or manually
aws cloudformation delete-stack --stack-name lab22-rightsizing-ec2

# Or with Terraform
cd terraform && terraform destroy -auto-approve
```

## Common Issues & Troubleshooting

### Issue: No recommendations after 14 days
**Solution:**
- Ensure CloudWatch agent is publishing metrics
- Verify instances have been running consistently
- Check Compute Optimizer is enabled: `aws compute-optimizer get-enrollment-status`
- Some instance types may not be supported

### Issue: CloudWatch agent not sending metrics
**Solution:**
- Check agent status: `sudo systemctl status amazon-cloudwatch-agent`
- Verify IAM role has CloudWatch permissions
- Review agent logs: `/opt/aws/amazon-cloudwatch-agent/logs/`

### Issue: Recommendations show "Insufficient Data"
**Solution:**
- Need minimum 30 consecutive hours of metrics
- Ensure instances haven't been stopped/started frequently
- Wait longer than 14 days if workload is irregular

## Key Takeaways for SAA-C03 Exam

1. **Compute Optimizer**: Free ML-based right-sizing recommendations
2. **14-Day Minimum**: Requires at least 14 days of metrics data
3. **CloudWatch Agent**: Required for memory metrics (not available by default)
4. **Performance Risk**: Balance cost savings with performance impact
5. **Instance Families**: Understand when to change families (C5 vs M5 vs R5)
6. **Continuous Optimization**: Right-sizing is ongoing, not one-time
7. **Auto Scaling**: Combine right-sizing with Auto Scaling for optimal results
8. **Cost vs Performance**: Not always smallest instance = best choice

## Best Practices Implemented

- Use Compute Optimizer for data-driven decisions
- Consider performance risk in recommendations
- Monitor instances for 14+ days before changes
- Implement changes during maintenance windows
- Start with "Very Low" risk recommendations
- Document baseline performance metrics
- Test changes in non-production first
- Use CloudWatch detailed monitoring
- Combine with Reserved Instances for additional savings
- Regular review cycle (monthly/quarterly)

## Next Steps

- **Lab 23:** Optimize S3 storage costs with lifecycle policies
- **Lab 24:** Implement Reserved Instances and Savings Plans
- **Lab 25:** Complete multi-tier application optimization
- Review AWS instance type offerings and use cases

## Additional Resources

- [AWS Compute Optimizer Documentation](https://docs.aws.amazon.com/compute-optimizer/)
- [EC2 Instance Types](https://aws.amazon.com/ec2/instance-types/)
- [CloudWatch Agent Configuration](https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/Install-CloudWatch-Agent.html)
- [Right-Sizing Best Practices](https://aws.amazon.com/aws-cost-management/aws-cost-optimization/right-sizing/)

## Practice Questions

See `exam-questions/questions.md` for 10 SAA-C03 practice questions related to this lab.
