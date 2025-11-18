# Lab 10: Practice Exam Questions

## SAA-C03 Practice Questions - EC2 Spot Instances

### Question 1
A company wants to save costs on batch processing workloads that can be interrupted. What is the MAXIMUM savings with Spot Instances?

A. 50%
B. 60%
C. 75%
D. 90%

**Answer: D** - Spot Instances provide up to 90% savings compared to On-Demand pricing.

**Domain:** Design Cost-Optimized Architectures (20%)

---

### Question 2
How much notice does AWS provide before interrupting a Spot Instance?

A. No notice
B. 30 seconds
C. 2 minutes
D. 5 minutes

**Answer: C** - EC2 provides 2-minute warning via CloudWatch Events before interrupting Spot Instances.

**Domain:** Design Resilient Architectures (26%)

---

### Question 3
Which Spot allocation strategy minimizes interruptions by launching instances in pools with most available capacity?

A. lowest-price
B. diversified
C. capacity-optimized
D. cost-balanced

**Answer: C** - capacity-optimized strategy selects Spot pools with optimal capacity, reducing interruption likelihood.

**Domain:** Design Cost-Optimized Architectures (20%)

---

### Question 4
A web application requires 4 instances minimum for baseline traffic with ability to scale to 10. How should you configure mixed instances for cost optimization and reliability?

A. 0 On-Demand base, 100% Spot above
B. 4 On-Demand base, 100% Spot above
C. 2 On-Demand base, 100% Spot above
D. 2 On-Demand base, 50% Spot above

**Answer: C** - 2 On-Demand base ensures minimum reliability, 100% Spot above base maximizes cost savings for burst capacity.

**Domain:** Design Cost-Optimized Architectures (20%)

---

### Question 5
Which workload is NOT suitable for Spot Instances?

A. Batch processing jobs
B. CI/CD build agents
C. Production database servers
D. Big data analytics

**Answer: C** - Databases are stateful and require high availability; interruptions would cause data loss or downtime.

**Domain:** Design Resilient Architectures (26%)

---

### Question 6
How can you receive Spot Instance interruption notifications?

A. CloudWatch Logs
B. EventBridge (CloudWatch Events)
C. SNS directly
D. EC2 Console only

**Answer: B** - EventBridge/CloudWatch Events sends EC2 Spot Instance Interruption Warnings 2 minutes before termination.

**Domain:** Design Resilient Architectures (26%)

---

### Question 7
What should you do to minimize interruption impact in Spot Fleet?

A. Use single instance type
B. Diversify across multiple instance types and AZs
C. Always choose cheapest instances
D. Set maximum price to current On-Demand price

**Answer: B** - Diversification across instance types and AZs reduces interruption risk by utilizing multiple Spot capacity pools.

**Domain:** Design Resilient Architectures (26%)

---

### Question 8
A company processes data nightly at 2 AM for 4 hours. The workload can handle interruptions with checkpointing. What is the MOST cost-effective solution?

A. On-Demand Instances started at 2 AM
B. Reserved Instances running 24/7
C. Spot Instances with checkpointing
D. Scheduled Reserved Instances

**Answer: C** - Spot Instances with checkpointing provides up to 90% savings for fault-tolerant batch workloads. Scheduled Reserved Instances are discontinued for new purchases.

**Domain:** Design Cost-Optimized Architectures (20%)

---

### Question 9
In a mixed instance Auto Scaling Group, what does OnDemandBaseCapacity parameter control?

A. Maximum On-Demand instances
B. Minimum On-Demand instances before using Spot
C. Percentage of Spot instances
D. Total instance count

**Answer: B** - OnDemandBaseCapacity is the minimum number of On-Demand instances before ASG uses Spot Instances for additional capacity.

**Domain:** Design Cost-Optimized Architectures (20%)

---

### Question 10
What happens when a Spot Instance is interrupted?

A. It is always stopped
B. It is always terminated
C. Behavior depends on interruption setting (stop, hibernate, or terminate)
D. It automatically converts to On-Demand

**Answer: C** - Spot Instance interruption behavior can be configured to stop, hibernate, or terminate. Default is terminate.

**Domain:** Design Resilient Architectures (26%)

---

## Additional Study Tips

**Spot Instance Key Concepts:**
- Up to 90% savings vs On-Demand
- 2-minute interruption warning
- Best for fault-tolerant workloads
- Not for stateful applications

**Allocation Strategies:**
- **capacity-optimized:** Recommended, minimizes interruptions
- **lowest-price:** Cheapest, higher interruption risk
- **diversified:** Spread across pools

**Mixed Instance Groups:**
- Base: On-Demand for reliability
- Above base: Percentage Spot for savings
- Instance diversification: 3-5 types recommended

**Cost Comparison:**
- Spot: 70-90% savings
- Reserved: 40-60% savings
- Savings Plans: Flexible commitments
- On-Demand: Most expensive, most flexible

**Interruption Handling:**
- EventBridge notifications
- Graceful shutdown scripts
- Checkpointing for stateful workloads
- Retry logic
- Load balancer connection draining
