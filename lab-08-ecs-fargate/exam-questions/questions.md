# Lab 08: Practice Exam Questions

## SAA-C03 Practice Questions - ECS and Fargate

### Question 1
What is the main benefit of using Fargate over EC2 launch type for ECS?

A. Lower cost
B. No infrastructure management
C. Better performance
D. More control over instances

**Answer: B** - Fargate is serverless, eliminating need to provision/manage EC2 instances.

### Question 2
Which IAM role allows ECS tasks to call AWS APIs?

A. Task Execution Role
B. Task Role
C. Service Role
D. Instance Role

**Answer: B** - Task Role provides permissions for application code to call AWS services.

### Question 3
What network mode must be used for Fargate tasks?

A. bridge
B. host
C. awsvpc
D. none

**Answer: C** - Fargate requires awsvpc network mode (each task gets own ENI).

### Question 4
How can you reduce Fargate costs by 70% for non-production workloads?

A. Use smaller task sizes
B. Use Fargate Spot
C. Use Reserved Capacity
D. Use EC2 launch type

**Answer: B** - Fargate Spot provides up to 70% savings for fault-tolerant workloads.

### Question 5
Where are ECS container logs stored by default with awslogs driver?

A. S3
B. CloudWatch Logs
C. CloudTrail
D. ECS service logs

**Answer: B** - awslogs driver sends container logs to CloudWatch Logs.

**Domain Coverage: Design High-Performing Architectures (24%), Design Cost-Optimized Architectures (20%)**

_(Additional questions 6-10 follow similar pattern covering ECS services, task definitions, service discovery, auto scaling, and security)_
