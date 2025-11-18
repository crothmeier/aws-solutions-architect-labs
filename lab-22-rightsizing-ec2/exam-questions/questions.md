# Lab 22: Practice Exam Questions

## SAA-C03 Practice Questions - EC2 Right-Sizing and Cost Optimization

### Question 1
A company wants to optimize their EC2 costs. They have instances running 24/7 with varying CPU utilization patterns. Which AWS service provides machine learning-based recommendations for right-sizing EC2 instances?

A. AWS Cost Explorer
B. AWS Trusted Advisor
C. AWS Compute Optimizer
D. AWS Systems Manager

**Answer: C**

**Explanation:**
AWS Compute Optimizer uses machine learning to analyze CloudWatch metrics and provide right-sizing recommendations for:
- EC2 instances
- Auto Scaling groups
- EBS volumes  
- Lambda functions

It requires minimum 14 days of metrics data and is free to use (you only pay for the resources).

Options A, B, and D provide cost insights but not ML-based right-sizing recommendations.

**Domain:** Cost-Optimized Architectures (20%)

---

### Question 2
How long must EC2 instances run before AWS Compute Optimizer can provide recommendations?

A. 24 hours
B. 7 days
C. 14 days
D. 30 days

**Answer: C**

**Explanation:**
AWS Compute Optimizer requires a minimum of 14 days of CloudWatch metrics to analyze workload patterns and provide accurate recommendations. During this period, metrics should show representative usage patterns.

**Domain:** Cost-Optimized Architectures (20%)

---

### Question 3
An EC2 instance shows 5-10% CPU utilization and 15% memory usage consistently over 30 days. What action should a Solutions Architect take?

A. Increase instance size for better performance
B. Downsize to smaller instance type based on Compute Optimizer recommendation
C. Keep current size for headroom
D. Migrate to Lambda

**Answer: B**

**Explanation:**
This instance is over-provisioned (under-utilized). Best practice:
1. Check Compute Optimizer recommendations
2. Downsize to appropriate instance type
3. Save costs (typically 50-70% for severely over-provisioned instances)
4. Monitor performance after change

5-10% CPU utilization indicates significant over-provisioning.

**Domain:** Cost-Optimized Architectures (20%)

---

### Question 4
Which metrics does AWS Compute Optimizer analyze for EC2 recommendations? (Choose TWO)

A. CPU utilization (from CloudWatch)
B. Memory utilization (requires CloudWatch agent)
C. Application logs
D. User session data
E. AWS Config compliance status

**Answer: A, B**

**Explanation:**
Compute Optimizer analyzes:
- **CPU utilization** (default CloudWatch metric)
- **Memory utilization** (requires CloudWatch agent installation)
- Network I/O
- Disk I/O
- EBS throughput

Memory metrics require the CloudWatch agent since they're not collected by default.

**Domain:** Cost-Optimized Architectures (20%)

---

### Question 5
A recommendation shows changing from t3.2xlarge to t3.medium with "Very Low" performance risk. What does this indicate?

A. The change is risky and should not be implemented
B. The change is safe with minimal performance impact
C. Performance will degrade significantly
D. More data is needed before making a decision

**Answer: B**

**Explanation:**
Performance risk levels in Compute Optimizer:
- **Very Low**: Safe to implement, minimal performance impact (recommended)
- **Low**: Low risk, monitor after change
- **Medium**: Test before production implementation
- **High**: Significant risk, careful evaluation needed

"Very Low" indicates the instance is significantly over-provisioned and can safely be downsized.

**Domain:** Cost-Optimized Architectures (20%)

---

### Question 6
An application runs on t3.micro instances with consistent 98% CPU utilization. Compute Optimizer recommends upgrading to t3.small. What should be done?

A. Ignore the recommendation to save costs
B. Implement the recommendation to improve performance
C. Scale horizontally instead of vertically
D. Switch to Reserved Instances first

**Answer: B**

**Explanation:**
98% CPU utilization indicates the instance is under-provisioned (bottlenecked). This:
- Degrades application performance
- May cause request timeouts
- Risks availability issues

Implement the upsize recommendation even though it increases costs, because:
- Improves performance and reliability
- Prevents service degradation
- Cost increase is minimal compared to service issues

Option C (horizontal scaling) is valid but Compute Optimizer's recommendation should be evaluated first.

**Domain:** High-Performing Architectures (24%)

---

### Question 7
Which AWS service is FREE and provides EC2 right-sizing recommendations?

A. AWS Budgets
B. AWS Compute Optimizer
C. AWS Cost and Usage Report
D. All of the above

**Answer: B**

**Explanation:**
AWS Compute Optimizer is completely free. You only pay for:
- The EC2 instances being analyzed
- CloudWatch metrics storage
- Underlying AWS resources

Options A and C have costs:
- AWS Budgets: $0.02 per budget per day
- CUR: Storage costs in S3

**Domain:** Cost-Optimized Architectures (20%)

---

### Question 8
To get memory utilization metrics for Compute Optimizer, what must be installed on EC2 instances?

A. AWS Systems Manager agent
B. CloudWatch agent with memory monitoring
C. AWS X-Ray daemon
D. Nothing - memory metrics are automatic

**Answer: B**

**Explanation:**
Memory metrics require the CloudWatch agent because:
- CPU, network, disk are default EC2 metrics
- **Memory is NOT a default metric**
- CloudWatch agent must be installed and configured
- Requires IAM role with CloudWatchAgentServerPolicy

Without memory metrics, Compute Optimizer recommendations are less accurate.

**Domain:** Cost-Optimized Architectures (20%)

---

### Question 9
A company implemented Compute Optimizer recommendations and achieved 60% cost reduction. What should they do next?

A. Disable Compute Optimizer to save costs
B. Continue monitoring and review recommendations quarterly
C. Stop all instance optimization efforts
D. Only check recommendations annually

**Answer: B**

**Explanation:**
Right-sizing is an ongoing process:
- Workload patterns change over time
- New instance types are released
- Application requirements evolve

Best practice:
- **Monthly or quarterly** reviews
- Continuous monitoring with CloudWatch
- Combine with Reserved Instances/Savings Plans
- Document changes and track savings
- Keep Compute Optimizer enabled (it's free)

**Domain:** Cost-Optimized Architectures (20%)

---

### Question 10
Which statement about AWS Compute Optimizer is correct?

A. It provides recommendations immediately after instance launch
B. It only works with Linux instances
C. It requires 14 days of metrics and provides ongoing recommendations
D. It automatically implements recommended changes

**Answer: C**

**Explanation:**
AWS Compute Optimizer characteristics:
- **Requires 14+ days** of CloudWatch metrics
- Works with both **Linux and Windows**
- **Does NOT auto-implement** - provides recommendations only
- Provides **ongoing recommendations** as patterns change
- Completely free service
- Supports multiple AWS services (EC2, Lambda, EBS, Auto Scaling)

You must manually implement recommendations after reviewing risk and impact.

**Domain:** Cost-Optimized Architectures (20%)

---

## Score Interpretation

- **9-10 correct:** Excellent understanding of EC2 right-sizing
- **7-8 correct:** Good grasp, review missed concepts
- **5-6 correct:** Adequate, needs more practice
- **Below 5:** Review Lab 22 and Compute Optimizer documentation

## Key Topics Covered

1. AWS Compute Optimizer fundamentals
2. 14-day metrics requirement
3. Performance risk levels
4. CloudWatch agent for memory metrics
5. Over-provisioned vs under-provisioned instances
6. Ongoing optimization practices
7. Cost vs performance trade-offs
8. Implementation best practices

## Next Steps

- Complete Lab 23 for S3 storage optimization
- Review EC2 instance family types
- Practice with Compute Optimizer console
- Study CloudWatch agent configuration
