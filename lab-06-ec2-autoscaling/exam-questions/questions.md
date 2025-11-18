# Lab 06: Practice Exam Questions

## SAA-C03 Practice Questions - EC2, Auto Scaling, and Instance Types

### Question 1
A company needs to deploy a web application that experiences variable traffic throughout the day. The traffic is lowest between 1 AM and 6 AM, with peak traffic from 9 AM to 5 PM. The application must maintain at least 2 instances for high availability. Which Auto Scaling configuration would be MOST cost-effective?

A. Use target tracking scaling with a CPU utilization target of 50%
B. Use simple scaling with a single CloudWatch alarm for CPU > 70%
C. Use scheduled scaling to increase capacity at 8:30 AM and decrease at 5:30 PM, combined with target tracking
D. Set desired capacity to peak load and disable dynamic scaling

**Answer: C**

**Explanation:**
Scheduled scaling combined with target tracking provides the most cost-effective solution:
- Scheduled scaling proactively adjusts capacity before predictable load changes
- Scale out before 9 AM peak (8:30 AM) ensures capacity is ready
- Scale in after 5 PM reduces costs during off-peak hours
- Target tracking handles unpredictable spikes within the day
- Option A alone would be reactive and may not scale fast enough for morning spike
- Option B (simple scaling) is less sophisticated and has cooldown periods
- Option D wastes money by maintaining peak capacity 24/7

**Domain:** Design Cost-Optimized Architectures (20%)

---

### Question 2
An application running on EC2 instances performs complex data analytics. The workload requires high CPU performance and runs for 4-6 hours daily at scheduled times. The workload is not fault-tolerant and cannot handle interruptions. Which instance purchasing option provides the BEST cost optimization?

A. On-Demand Instances for flexibility
B. Spot Instances for 90% cost savings
C. Scheduled Reserved Instances for recurring workloads
D. Savings Plans with 1-year commitment

**Answer: C**

**Explanation:**
Scheduled Reserved Instances are optimal for:
- Recurring workloads at specific times (4-6 hours daily)
- Predictable schedules
- Significant cost savings (compared to On-Demand)
- Guaranteed capacity reservation

Why not others:
- Option A: On-Demand is most expensive for recurring workloads
- Option B: Spot Instances can be interrupted, workload is not fault-tolerant
- Option D: Savings Plans are better for continuous workloads, not short scheduled windows

Note: AWS discontinued new purchases of Scheduled Reserved Instances but may still appear on exam. For current implementations, use On-Demand with scheduled Auto Scaling or consider Savings Plans.

**Domain:** Design Cost-Optimized Architectures (20%)

---

### Question 3
A company's Auto Scaling group launches instances in private subnets across 3 Availability Zones. The User Data script installs application dependencies from the internet. Instances are failing to launch successfully. What is the MOST likely cause?

A. The Security Group doesn't allow outbound HTTPS traffic
B. The private subnets don't have a route to a NAT Gateway
C. The launch template is using an outdated AMI
D. The Auto Scaling group health check grace period is too short

**Answer: B**

**Explanation:**
For EC2 User Data scripts to download packages from the internet in private subnets:
1. Private subnets need a route to a NAT Gateway (or NAT Instance)
2. NAT Gateway must be in a public subnet
3. Public subnet must have a route to an Internet Gateway

Without NAT Gateway route:
- Instances can't reach internet to download dependencies
- User Data script fails
- Instance may appear running but application won't work

Why not others:
- Option A: Default security groups allow all outbound traffic
- Option C: Outdated AMI would still launch (just with old software)
- Option D: Health check grace period affects termination, not launch failure

**Domain:** Design High-Performing Architectures (24%)

---

### Question 4
Which EC2 instance type should be used for a high-performance computing (HPC) application that performs complex calculations and requires maximum CPU performance?

A. T3 instances (burstable performance)
B. C5 instances (compute optimized)
C. R5 instances (memory optimized)
D. M5 instances (general purpose)

**Answer: B**

**Explanation:**
Instance type selection guide:
- **C5 (Compute Optimized)**: High CPU-to-memory ratio, best for CPU-intensive workloads
  - Use cases: HPC, batch processing, gaming servers, scientific modeling
- **T3 (Burstable)**: Variable CPU performance, baseline with burst
  - Use cases: Web servers, development, microservices
- **R5 (Memory Optimized)**: High memory-to-CPU ratio
  - Use cases: Databases, in-memory caches, big data analytics
- **M5 (General Purpose)**: Balanced CPU, memory, and network
  - Use cases: Application servers, medium databases

For maximum CPU performance and complex calculations, C5 is optimal.

**Domain:** Design High-Performing Architectures (24%)

---

### Question 5
An Auto Scaling group manages web application instances. During a scale-out event, new instances take 5 minutes to initialize and become ready to serve traffic, but Auto Scaling terminates them after 2 minutes for failing health checks. What should be configured?

A. Increase the health check grace period to 300 seconds
B. Change the health check type from ELB to EC2
C. Reduce the health check interval
D. Disable health checks during scale-out events

**Answer: A**

**Explanation:**
Health check grace period:
- Time Auto Scaling waits before checking instance health
- Allows instances to initialize before health checks begin
- Default is 300 seconds (5 minutes)
- Should be set to match or exceed initialization time

The issue:
- Instances need 5 minutes (300 seconds) to initialize
- Current grace period appears to be 120 seconds
- Instances are terminated before they're ready

Solution: Set grace period to 300+ seconds

Why not others:
- Option B: EC2 health checks only verify instance is running, not application readiness
- Option C: Shorter intervals would make problem worse
- Option D: Disabling health checks defeats the purpose of Auto Scaling

**Domain:** Design Resilient Architectures (26%)

---

### Question 6
A company wants to use EC2 User Data to configure instances at launch. The configuration includes sensitive database credentials. What is the MOST secure approach?

A. Hardcode credentials in the User Data script
B. Store credentials in Systems Manager Parameter Store and retrieve them in User Data
C. Pass credentials as CloudFormation parameters
D. Store credentials in an S3 bucket and download them in User Data

**Answer: B**

**Explanation:**
AWS Systems Manager Parameter Store (or Secrets Manager):
- Secure storage for configuration and secrets
- Encryption at rest using KMS
- Integrated with IAM for access control
- Can be accessed from User Data scripts
- Supports automatic rotation (Secrets Manager)

Example User Data:
```bash
#!/bin/bash
DB_PASSWORD=$(aws ssm get-parameter --name /prod/db/password --with-decryption --query Parameter.Value --output text)
```

Why not others:
- Option A: User Data is visible in EC2 console and can be retrieved via metadata service
- Option C: CloudFormation parameters are logged and visible in stack details
- Option D: Requires S3 bucket permissions, credentials still in plaintext in bucket

**Domain:** Design Secure Architectures (30%)

---

### Question 7
An application requires exactly 4 EC2 instances to function properly. The application cannot run with fewer instances, and additional instances provide no benefit. How should the Auto Scaling group be configured?

A. Min: 2, Max: 6, Desired: 4
B. Min: 4, Max: 4, Desired: 4
C. Min: 4, Max: 8, Desired: 4
D. Min: 3, Max: 5, Desired: 4

**Answer: B**

**Explanation:**
For fixed capacity requirements:
- Set Min = Max = Desired = required number
- Auto Scaling maintains exactly that number of instances
- Replaces failed instances automatically
- No dynamic scaling occurs

This provides:
- High availability (automatic replacement of failed instances)
- Fixed capacity (exactly 4 instances always)
- No cost from over-provisioning
- No performance issues from under-provisioning

Why not others:
- Option A: Could scale down to 2 (application won't work)
- Option C: Could scale up unnecessarily (wasted cost)
- Option D: Could scale down to 3 (application won't work)

**Domain:** Design Resilient Architectures (26%)

---

### Question 8
A company needs to test a new Auto Scaling configuration before deploying to production. They want to gradually shift traffic to new instances. Which deployment strategy should they use?

A. Update the launch template version and let Auto Scaling replace instances
B. Create a new Auto Scaling group and use weighted target groups in ALB
C. Use AWS CodeDeploy blue/green deployment
D. Manually terminate instances one at a time to force replacement

**Answer: B**

**Explanation:**
Weighted target groups strategy:
1. Create new Auto Scaling group with new configuration
2. Register both ASGs to different target groups
3. Use weighted routing in ALB (e.g., 90% old, 10% new)
4. Gradually shift weights (80/20, 70/30, etc.)
5. Monitor metrics, rollback if issues
6. Complete cutover when confident

Benefits:
- Zero-downtime deployment
- Easy rollback
- Gradual traffic shift
- Test with real traffic

Why not others:
- Option A: Instance termination policies may cause downtime, not gradual
- Option C: CodeDeploy blue/green is for application code, not infrastructure changes
- Option D: Manual and risky, not automated or gradual

**Domain:** Design High-Performing Architectures (24%)

---

### Question 9
An Auto Scaling group uses target tracking scaling policy to maintain 50% CPU utilization. During traffic spikes, CPU reaches 80% before new instances launch. Users experience slow response times. What can improve responsiveness?

A. Lower the target utilization to 40%
B. Change to step scaling with multiple steps
C. Increase the maximum instance count
D. Use larger instance types

**Answer: A**

**Explanation:**
Target tracking scaling behavior:
- Maintains metric around target value
- Scales out when metric exceeds target
- Scales in when metric is below target
- Adding buffer prevents reaching resource limits

Lowering target to 40%:
- More headroom before hitting capacity
- Instances launch sooner (at 40% vs 50%)
- Reduces lag time in scaling response
- Prevents performance degradation

Why not others:
- Option B: Step scaling gives more control but doesn't solve the fundamental issue
- Option C: Max count doesn't affect when scaling starts
- Option D: Doesn't address scaling responsiveness

**Domain:** Design High-Performing Architectures (24%)

---

### Question 10
A company runs a batch processing workload that requires high memory. The workload runs daily at 2 AM, processes for 3 hours, and can tolerate interruptions. Current costs are $500/month using On-Demand r5.xlarge instances. What provides the BEST cost optimization?

A. Purchase a 1-year Reserved Instance for r5.xlarge
B. Use r5.xlarge Spot Instances with Auto Scaling
C. Use Spot Fleet with multiple instance types (r5.large, r5.xlarge, r4.xlarge)
D. Switch to m5.xlarge instances to reduce costs

**Answer: C**

**Explanation:**
Spot Fleet with diversification:
- Provides up to 90% savings vs On-Demand
- Multiple instance types increase availability
- Diversification reduces interruption risk
- Auto Scaling manages capacity
- Workload tolerates interruptions

Cost comparison:
- On-Demand r5.xlarge: ~$0.252/hour × 90 hours/month = ~$22.68/month
- Spot (70-90% savings): ~$2-7/month
- Reserved (40-60% savings): ~$9-14/month

Why not others:
- Option A: Reserved Instance saves money but requires 1-year commitment and doesn't maximize savings
- Option B: Single instance type has higher interruption risk
- Option D: m5.xlarge has less memory, may not meet requirements

**Domain:** Design Cost-Optimized Architectures (20%)

---

## Additional Study Tips

### Auto Scaling Key Concepts
1. **Launch Templates** vs Launch Configurations (templates preferred)
2. **Health Check Types**: EC2 vs ELB
3. **Scaling Policies**: Target tracking, step, simple, scheduled
4. **Cooldown Periods**: Prevent rapid scaling
5. **Termination Policies**: Which instances to terminate first

### EC2 Instance Types
- **T3/T2**: Burstable, web servers, dev/test
- **M5**: General purpose, balanced
- **C5**: Compute optimized, CPU-intensive
- **R5**: Memory optimized, databases
- **I3**: Storage optimized, NoSQL
- **P3**: GPU, machine learning
- **G4**: Graphics, gaming

### Cost Optimization
- **On-Demand**: Baseline, no commitment
- **Reserved**: 1 or 3 year, up to 72% savings
- **Spot**: Up to 90% savings, interruptible
- **Savings Plans**: Flexible commitments
- **Scheduled Reserved**: Specific time windows (discontinued for new purchases)

### User Data Best Practices
1. Use Parameter Store/Secrets Manager for sensitive data
2. Log output to CloudWatch Logs
3. Test scripts before deployment
4. Keep scripts idempotent
5. Use cloud-init for complex configurations
