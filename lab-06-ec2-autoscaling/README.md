# Lab 06: EC2 Instance Types, User Data, and Auto Scaling

**Difficulty:** Intermediate
**Estimated Time:** 60 minutes
**Cost:** ~$1.50/hour

## Objectives

By completing this lab, you will:

1. Understand different EC2 instance types (t3, c5, r5, m5) and their use cases
2. Use EC2 User Data for automated instance bootstrapping
3. Create launch templates with custom configurations
4. Implement Auto Scaling Groups with dynamic scaling
5. Configure CPU-based scaling policies
6. Monitor Auto Scaling activities and metrics

## Architecture Diagram

```
┌──────────────────────────────────────────────────────────────────────┐
│                      VPC (10.0.0.0/16)                               │
│                                                                      │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │              Auto Scaling Group                             │   │
│  │          (Min: 2, Max: 6, Desired: 2)                      │   │
│  │                                                             │   │
│  │  ┌──────────────────┐         ┌──────────────────┐        │   │
│  │  │   AZ us-east-1a  │         │   AZ us-east-1b  │        │   │
│  │  │                  │         │                  │        │   │
│  │  │  ┌────────────┐  │         │  ┌────────────┐  │        │   │
│  │  │  │ EC2 t3     │  │         │  │ EC2 t3     │  │        │   │
│  │  │  │ (Web)      │  │         │  │ (Web)      │  │        │   │
│  │  │  └────────────┘  │         │  └────────────┘  │        │   │
│  │  │                  │         │                  │        │   │
│  │  │  Public Subnet   │         │  Public Subnet   │        │   │
│  │  │  10.0.1.0/24    │         │  10.0.2.0/24    │        │   │
│  │  └──────────────────┘         └──────────────────┘        │   │
│  │                                                             │   │
│  │  Scale Out Trigger: CPU > 70% for 2 minutes               │   │
│  │  Scale In Trigger: CPU < 30% for 5 minutes                │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                                                                      │
│  ┌────────────────────────────────────────────┐                    │
│  │         CloudWatch Alarms                  │                    │
│  │  - High CPU Alarm (Scale Out)             │                    │
│  │  - Low CPU Alarm (Scale In)               │                    │
│  └────────────────────────────────────────────┘                    │
│                                                                      │
│  ┌────────────────────────────────────────────┐                    │
│  │         Launch Template                    │                    │
│  │  - Instance Type: t3.micro                │                    │
│  │  - AMI: Amazon Linux 2023                 │                    │
│  │  - User Data: Apache + Stress Tool        │                    │
│  └────────────────────────────────────────────┘                    │
└──────────────────────────────────────────────────────────────────────┘
```

## Key Concepts

### EC2 Instance Types

**T3 (Burstable Performance)**
- Use Case: Web servers, development environments
- Features: Baseline CPU with burst capability
- Example: t3.micro, t3.small, t3.medium

**C5 (Compute Optimized)**
- Use Case: High-performance computing, batch processing
- Features: High CPU-to-memory ratio
- Example: c5.large, c5.xlarge

**R5 (Memory Optimized)**
- Use Case: Databases, caching, in-memory analytics
- Features: High memory-to-CPU ratio
- Example: r5.large, r5.xlarge

**M5 (General Purpose)**
- Use Case: Balanced workloads, application servers
- Features: Balanced CPU, memory, and network
- Example: m5.large, m5.xlarge

### EC2 User Data

- Scripts executed at instance launch
- Runs as root user
- Used for bootstrapping and configuration
- Runs only once at first boot (by default)

### Auto Scaling Components

**Launch Template**
- Blueprint for EC2 instances
- Defines AMI, instance type, security groups
- Supports versioning
- Recommended over Launch Configurations

**Auto Scaling Group (ASG)**
- Manages fleet of EC2 instances
- Maintains desired capacity
- Distributes instances across AZs
- Integrates with ELB for health checks

**Scaling Policies**
- **Target Tracking:** Maintain specific metric (e.g., 50% CPU)
- **Step Scaling:** Scale based on CloudWatch alarms
- **Simple Scaling:** Single adjustment based on alarm

## Prerequisites

- AWS Account
- AWS CLI configured
- VPC with public subnets (can use default VPC)
- Basic understanding of EC2

## Deployment Options

### Option 1: CloudFormation (Recommended)

```bash
cd lab-06-ec2-autoscaling

# Deploy the stack
aws cloudformation create-stack \
  --stack-name lab06-ec2-autoscaling \
  --template-body file://cloudformation/template.yaml \
  --parameters ParameterKey=EnvironmentName,ParameterValue=Lab06 \
  --capabilities CAPABILITY_IAM \
  --region us-east-1

# Wait for completion (5-10 minutes)
aws cloudformation wait stack-create-complete \
  --stack-name lab06-ec2-autoscaling \
  --region us-east-1

# Get outputs
aws cloudformation describe-stacks \
  --stack-name lab06-ec2-autoscaling \
  --query 'Stacks[0].Outputs' \
  --region us-east-1
```

### Option 2: Terraform

```bash
cd lab-06-ec2-autoscaling/terraform

# Initialize Terraform
terraform init

# Review plan
terraform plan

# Apply configuration
terraform apply -auto-approve

# View outputs
terraform output
```

### Option 3: Automated Script

```bash
cd lab-06-ec2-autoscaling
./scripts/deploy.sh
```

## Testing & Validation

```bash
# Run comprehensive tests
./scripts/test.sh

# Expected validations:
# ✓ Auto Scaling Group created with correct configuration
# ✓ Launch Template exists with proper User Data
# ✓ 2 instances running (desired capacity)
# ✓ Instances distributed across 2 AZs
# ✓ CloudWatch alarms configured
# ✓ Instances accessible via HTTP
# ✓ User Data script executed successfully
```

## Manual Testing Steps

### 1. Verify Auto Scaling Group

```bash
# Get ASG details
ASG_NAME=$(aws autoscaling describe-auto-scaling-groups \
  --query 'AutoScalingGroups[?contains(AutoScalingGroupName, `lab06`)].AutoScalingGroupName' \
  --output text)

aws autoscaling describe-auto-scaling-groups \
  --auto-scaling-group-names $ASG_NAME
```

### 2. Test Instance Accessibility

```bash
# Get instance public IPs
aws ec2 describe-instances \
  --filters "Name=tag:aws:autoscaling:groupName,Values=$ASG_NAME" \
            "Name=instance-state-name,Values=running" \
  --query 'Reservations[].Instances[].PublicIpAddress' \
  --output table

# Test web server (replace with actual IP)
curl http://<INSTANCE_PUBLIC_IP>
```

### 3. Trigger Scale Out (Add Load)

```bash
# SSH into an instance
INSTANCE_IP=$(aws ec2 describe-instances \
  --filters "Name=tag:aws:autoscaling:groupName,Values=$ASG_NAME" \
            "Name=instance-state-name,Values=running" \
  --query 'Reservations[0].Instances[0].PublicIpAddress' \
  --output text)

ssh -i your-key.pem ec2-user@$INSTANCE_IP

# Generate CPU load (run on instance)
stress-ng --cpu 2 --timeout 300s --metrics-brief
```

### 4. Monitor Scaling Activity

```bash
# Watch ASG activities
aws autoscaling describe-scaling-activities \
  --auto-scaling-group-name $ASG_NAME \
  --max-records 10

# Monitor CloudWatch metrics
aws cloudwatch get-metric-statistics \
  --namespace AWS/EC2 \
  --metric-name CPUUtilization \
  --dimensions Name=AutoScalingGroupName,Value=$ASG_NAME \
  --start-time $(date -u -d '10 minutes ago' +%Y-%m-%dT%H:%M:%S) \
  --end-time $(date -u +%Y-%m-%dT%H:%M:%S) \
  --period 60 \
  --statistics Average
```

### 5. Test Scale In

```bash
# Stop the stress test
# Wait 5-10 minutes
# Verify instance count returns to desired capacity (2)

aws autoscaling describe-auto-scaling-groups \
  --auto-scaling-group-names $ASG_NAME \
  --query 'AutoScalingGroups[0].Instances[].InstanceId'
```

## Cost Estimation

```bash
# Run cost calculator
python3 cost-calculator/estimate.py

# Expected monthly cost: ~$12-18 (with auto scaling)
# Breakdown:
# - 2x t3.micro instances (baseline): ~$6.14/month each
# - Auto Scaling: Free
# - CloudWatch Alarms: $0.10/alarm/month
# - Data transfer: ~$1-2/month
# - During scale-out events: Additional instance costs
#
# Cost optimization tips:
# - Use Reserved Instances for baseline capacity
# - Consider Savings Plans
# - Use Spot Instances for flexible workloads
```

## Cleanup

```bash
# Option 1: Automated cleanup
./scripts/cleanup.sh

# Option 2: CloudFormation
aws cloudformation delete-stack --stack-name lab06-ec2-autoscaling

# Option 3: Terraform
cd terraform
terraform destroy -auto-approve
```

## Common Issues & Troubleshooting

### Issue: Instances not launching
**Solution:** Check service quotas for EC2 instances in your region

### Issue: User Data script not executing
**Solution:** Check `/var/log/cloud-init-output.log` on the instance

### Issue: Auto Scaling not triggering
**Solution:**
- Verify CloudWatch alarms are in ALARM state
- Check metric data is being collected
- Ensure scaling policies are properly configured

### Issue: Cannot connect to instances
**Solution:**
- Verify security group allows inbound traffic (SSH port 22, HTTP port 80)
- Ensure instances have public IP addresses
- Check route table has route to Internet Gateway

## Key Takeaways for SAA-C03 Exam

1. **Instance Types:** Choose based on workload characteristics
   - T3: Burstable for variable workloads
   - C5: CPU-intensive applications
   - R5: Memory-intensive workloads
   - M5: General purpose balanced workloads

2. **User Data:** Automate instance configuration and bootstrapping

3. **Launch Templates:** Preferred over Launch Configurations
   - Support versioning
   - More features (e.g., T2/T3 unlimited, mixed instance types)

4. **Auto Scaling:**
   - Minimum 2 AZs for high availability
   - Use target tracking for simple scenarios
   - Step scaling for more control
   - Cool-down periods prevent rapid scaling

5. **Scaling Policies:**
   - Scale out quickly (performance)
   - Scale in slowly (cost optimization)

6. **CloudWatch Integration:**
   - Monitor ASG metrics
   - Create custom alarms
   - Track scaling activities

## Advanced Scenarios

### Scenario 1: Multiple Instance Types
Modify the launch template to support mixed instance types:
- Primary: t3.micro
- Secondary: t3a.micro (AMD-based, cheaper)

### Scenario 2: Scheduled Scaling
Add scheduled actions for predictable load patterns:
- Scale out at 8 AM (business hours)
- Scale in at 6 PM (after hours)

### Scenario 3: Custom Metrics
Create custom CloudWatch metrics:
- Application-specific metrics
- Memory utilization
- Disk space

## Next Steps

- **Lab 07:** Add Application Load Balancer with health checks
- **Lab 10:** Integrate Spot Instances for cost optimization
- **Advanced:** Implement predictive scaling

## Additional Resources

- [EC2 Instance Types](https://aws.amazon.com/ec2/instance-types/)
- [Auto Scaling Groups](https://docs.aws.amazon.com/autoscaling/ec2/userguide/auto-scaling-groups.html)
- [Launch Templates](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/ec2-launch-templates.html)
- [Dynamic Scaling](https://docs.aws.amazon.com/autoscaling/ec2/userguide/as-scale-based-on-demand.html)
- [EC2 User Data](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/user-data.html)

## Practice Questions

See `exam-questions/questions.md` for 10 SAA-C03 practice questions related to this lab.
