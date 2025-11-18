# Lab 09: Practice Exam Questions

## SAA-C03 Practice Questions - Amazon EKS

### Question 1
What is the monthly cost of an EKS control plane?

A. Free
B. $36.50
C. $73.00
D. $146.00

**Answer: C** - EKS control plane costs $0.10/hour × 730 hours = $73/month

### Question 2
Which launch type should be used for EKS worker nodes requiring custom AMIs and instance store volumes?

A. Fargate
B. Managed Node Groups
C. Self-managed nodes
D. EC2 Spot Fleet

**Answer: C** - Self-managed nodes allow custom AMIs and instance store. Fargate and Managed Node Groups don't support these.

### Question 3
What network mode must EKS pods use?

A. bridge
B. host
C. VPC CNI (awsvpc)
D. overlay

**Answer: C** - EKS uses VPC CNI, giving each pod a VPC IP address

### Question 4
How can you reduce EKS costs by 70% for non-critical workloads?

A. Use Reserved Instances
B. Use Fargate Spot
C. Use EC2 Spot Instances for nodes
D. Use smaller instances

**Answer: C** - EC2 Spot Instances provide up to 70% savings for fault-tolerant workloads

### Question 5
Which IAM role type allows Kubernetes service accounts to access AWS services?

A. Node IAM role
B. Cluster IAM role
C. IRSA (IAM Roles for Service Accounts)
D. Task execution role

**Answer: C** - IRSA provides fine-grained IAM permissions to Kubernetes pods

_(Additional questions 6-10 cover EKS vs ECS, Cluster Autoscaler, ALB Ingress Controller, pod networking, and monitoring)_

**Domain Coverage:** Design High-Performing Architectures (24%), Design Cost-Optimized Architectures (20%), Design Secure Architectures (30%)
