# Lab 08: ECS with Fargate - Containerized Applications

**Difficulty:** Advanced
**Estimated Time:** 90 minutes
**Cost:** ~$1.50/hour

## Objectives

By completing this lab, you will:

1. Create an Amazon ECR repository for container images
2. Build and push a Docker container to ECR
3. Deploy an ECS cluster using Fargate launch type
4. Create ECS task definitions with container configurations
5. Deploy ECS services with auto scaling
6. Integrate ECS with Application Load Balancer
7. Implement CloudWatch Container Insights for monitoring
8. Understand serverless container orchestration

## Architecture Diagram

```
                          Internet
                             │
                             ▼
                   ┌─────────────────┐
                   │ Application     │
                   │ Load Balancer   │
                   └────────┬────────┘
                            │
┌───────────────────────────┴───────────────────────────────┐
│                    VPC (10.0.0.0/16)                      │
│                                                           │
│    ┌──────────────────────────────────────────┐          │
│    │           ECS Cluster (Fargate)          │          │
│    │                                          │          │
│    │  ┌────────────────────────────────────┐  │          │
│    │  │        ECS Service                 │  │          │
│    │  │    Desired Count: 2                │  │          │
│    │  │    Auto Scaling: 2-10 tasks        │  │          │
│    │  └────────────────────────────────────┘  │          │
│    │                                          │          │
│    │  ┌──────────┐      ┌──────────┐        │          │
│    │  │  Fargate │      │  Fargate │        │          │
│    │  │   Task   │      │   Task   │        │          │
│    │  │          │      │          │        │          │
│    │  │ [Container] │   │ [Container] │     │          │
│    │  │  Port 80  │     │  Port 80  │      │          │
│    │  └─────┬────┘      └─────┬────┘        │          │
│    │        │                 │              │          │
│    │   Public Subnet     Public Subnet       │          │
│    │   10.0.1.0/24      10.0.2.0/24         │          │
│    │   AZ us-east-1a    AZ us-east-1b       │          │
│    └──────────────────────────────────────────┘          │
│                                                           │
│    ┌──────────────────────────────────────────┐          │
│    │         Amazon ECR Repository            │          │
│    │     (Container Image Storage)            │          │
│    └──────────────────────────────────────────┘          │
│                                                           │
│    ┌──────────────────────────────────────────┐          │
│    │       CloudWatch Logs & Insights         │          │
│    │    (Container Monitoring & Logging)      │          │
│    └──────────────────────────────────────────┘          │
└───────────────────────────────────────────────────────────┘
```

## Key Concepts

### Amazon ECS (Elastic Container Service)

**Launch Types:**
- **Fargate:** Serverless, AWS manages infrastructure
- **EC2:** You manage EC2 instances in cluster

**Components:**
- **Cluster:** Logical grouping of tasks/services
- **Task Definition:** Blueprint (like Dockerfile++)
- **Task:** Running instance of task definition
- **Service:** Maintains desired count of tasks

### AWS Fargate

**Benefits:**
- No server management
- Pay only for resources used
- Automatic scaling
- Built-in security isolation

**Use Cases:**
- Microservices
- Batch processing
- Web applications
- CI/CD pipelines

### Amazon ECR (Elastic Container Registry)

**Features:**
- Fully managed Docker registry
- Integrated with ECS/EKS
- Image scanning for vulnerabilities
- Lifecycle policies for cleanup
- Encryption at rest

### ECS Service Auto Scaling

**Scaling Types:**
- **Target Tracking:** CPU, memory, ALB metrics
- **Step Scaling:** Multiple scaling steps
- **Scheduled Scaling:** Predictable patterns

## Prerequisites

- AWS Account
- AWS CLI configured
- Docker installed locally (for building images)
- Basic Docker knowledge

## Deployment Options

### Option 1: CloudFormation (Recommended)

```bash
cd lab-08-ecs-fargate

# Deploy infrastructure
aws cloudformation create-stack \
  --stack-name lab08-ecs-fargate \
  --template-body file://cloudformation/template.yaml \
  --parameters ParameterKey=EnvironmentName,ParameterValue=Lab08 \
  --capabilities CAPABILITY_IAM \
  --region us-east-1

# Wait for completion
aws cloudformation wait stack-create-complete \
  --stack-name lab08-ecs-fargate \
  --region us-east-1

# Build and push container image
./scripts/build-and-push.sh

# Deploy ECS service
./scripts/deploy-service.sh
```

### Option 2: Terraform

```bash
cd lab-08-ecs-fargate/terraform

terraform init
terraform plan
terraform apply -auto-approve

# Build and push image
../scripts/build-and-push.sh
```

### Option 3: Automated Script

```bash
cd lab-08-ecs-fargate
./scripts/deploy.sh
```

## Testing & Validation

```bash
# Run tests
./scripts/test.sh

# Expected validations:
# ✓ ECR repository created
# ✓ Container image pushed
# ✓ ECS cluster active
# ✓ ECS service running with desired tasks
# ✓ Tasks in RUNNING state
# ✓ ALB routing to healthy tasks
# ✓ CloudWatch Logs receiving container logs
# ✓ Service auto scaling configured
```

## Manual Testing

### 1. Check ECS Cluster

```bash
CLUSTER_NAME=Lab08-Cluster

aws ecs describe-clusters --clusters $CLUSTER_NAME
```

### 2. Verify Service Status

```bash
SERVICE_NAME=Lab08-Service

aws ecs describe-services \
  --cluster $CLUSTER_NAME \
  --services $SERVICE_NAME
```

### 3. List Running Tasks

```bash
aws ecs list-tasks --cluster $CLUSTER_NAME --service-name $SERVICE_NAME

# Get task details
TASK_ARN=$(aws ecs list-tasks --cluster $CLUSTER_NAME --service-name $SERVICE_NAME --query 'taskArns[0]' --output text)

aws ecs describe-tasks --cluster $CLUSTER_NAME --tasks $TASK_ARN
```

### 4. Access Application

```bash
# Get ALB DNS
ALB_DNS=$(aws cloudformation describe-stacks \
  --stack-name lab08-ecs-fargate \
  --query 'Stacks[0].Outputs[?OutputKey==`LoadBalancerDNS`].OutputValue' \
  --output text)

# Test application
curl http://$ALB_DNS
```

### 5. View Container Logs

```bash
# Via CloudWatch Logs
aws logs tail /ecs/lab08-app --follow

# Via ECS console or CLI
aws ecs describe-task-definition --task-definition lab08-task
```

### 6. Test Auto Scaling

```bash
# Generate load to trigger scaling
ab -n 100000 -c 100 http://$ALB_DNS/

# Watch task count increase
watch -n 5 "aws ecs describe-services --cluster $CLUSTER_NAME --services $SERVICE_NAME --query 'services[0].runningCount'"
```

## Cost Estimation

```bash
python3 cost-calculator/estimate.py

# Expected monthly cost: ~$25-40
# Breakdown:
# - Fargate vCPU: $0.04048/vCPU/hour × 0.25 vCPU × 2 tasks × 730h = ~$14.78
# - Fargate Memory: $0.004445/GB/hour × 0.5 GB × 2 tasks × 730h = ~$3.25
# - ALB: ~$16.20 base + LCU charges
# - ECR Storage: $0.10/GB/month (minimal for small images)
# - Data Transfer: ~$1-2/month
# - CloudWatch Logs: ~$0.50/GB ingested
#
# Cost Optimization:
# - Use Fargate Spot for 70% savings (non-production)
# - Implement ECR lifecycle policies
# - Right-size task CPU/memory
# - Use CloudWatch Logs retention policies
```

## Cleanup

```bash
# Option 1: Automated
./scripts/cleanup.sh

# Option 2: CloudFormation
aws ecs update-service --cluster Lab08-Cluster --service Lab08-Service --desired-count 0
aws cloudformation delete-stack --stack-name lab08-ecs-fargate

# Option 3: Terraform
cd terraform
terraform destroy -auto-approve
```

## Common Issues & Troubleshooting

### Issue: Tasks fail to start
**Solutions:**
- Check CloudWatch Logs for container errors
- Verify IAM task role permissions
- Ensure container image exists in ECR
- Check security groups allow ALB → task communication

### Issue: Cannot pull image from ECR
**Solution:**
- Verify task execution role has ECR permissions
- Check ECR repository policy
- Ensure tasks are in subnets with NAT Gateway or ECR VPC endpoints

### Issue: Tasks not registering with ALB
**Solution:**
- Verify security group allows ALB health check port
- Check target group health check configuration
- Ensure awsvpc network mode is used

## Key Takeaways for SAA-C03 Exam

1. **Fargate vs EC2 Launch Type:**
   - Fargate: Serverless, no instance management, per-task pricing
   - EC2: More control, potentially lower cost at scale, instance management

2. **Task Definitions:**
   - Contains container definitions (image, CPU, memory, ports)
   - Task role: Permissions for container to call AWS APIs
   - Execution role: Permissions for ECS to pull images, write logs

3. **Networking:**
   - awsvpc mode: Each task gets ENI with private IP
   - Tasks in public subnets need public IP or NAT for internet
   - Use security groups for task-level security

4. **Service Discovery:**
   - AWS Cloud Map integration
   - Route 53 Auto Naming
   - Enables service-to-service communication

5. **Auto Scaling:**
   - Target tracking on CPU, memory, or ALB metrics
   - Fargate scales faster than EC2 (no instance provisioning)

6. **Monitoring:**
   - CloudWatch Container Insights for cluster metrics
   - CloudWatch Logs for container output
   - X-Ray for distributed tracing

## Next Steps

- **Lab 09:** Deploy Kubernetes applications on EKS
- **Advanced:** Implement CI/CD with CodePipeline and ECS
- **Advanced:** Multi-region ECS deployment

## Additional Resources

- [Amazon ECS](https://docs.aws.amazon.com/ecs/)
- [AWS Fargate](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/AWS_Fargate.html)
- [Amazon ECR](https://docs.aws.amazon.com/ecr/)
- [ECS Task Definitions](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/task_definitions.html)
- [ECS Service Auto Scaling](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/service-auto-scaling.html)

## Practice Questions

See `exam-questions/questions.md` for 10 SAA-C03 practice questions related to this lab.
