# Lab 07: Application Load Balancer with Auto Scaling Groups

**Difficulty:** Intermediate
**Estimated Time:** 75 minutes
**Cost:** ~$2.00/hour

## Objectives

By completing this lab, you will:

1. Deploy an Application Load Balancer (ALB) with listeners and target groups
2. Configure ALB health checks for application-aware monitoring
3. Integrate ALB with Auto Scaling Groups for automatic instance registration
4. Implement sticky sessions (session affinity)
5. Configure SSL/TLS termination with ACM certificates
6. Set up target tracking scaling policies based on ALB metrics
7. Understand ALB routing rules and path-based routing

## Architecture Diagram

```
                          Internet
                             │
                             ▼
                   ┌─────────────────┐
                   │  Route 53 DNS   │
                   │  (Optional)     │
                   └────────┬────────┘
                            │
                            ▼
┌───────────────────────────────────────────────────────────────┐
│                    VPC (10.0.0.0/16)                          │
│                                                               │
│                ┌──────────────────────┐                       │
│                │ Application Load     │                       │
│                │ Balancer (ALB)       │                       │
│                │ - SSL Termination    │                       │
│                │ - Health Checks      │                       │
│                │ - Sticky Sessions    │                       │
│                └──────────┬───────────┘                       │
│                           │                                   │
│              ┌────────────┴────────────┐                      │
│              ▼                         ▼                      │
│    ┌─────────────────┐       ┌─────────────────┐            │
│    │  Target Group   │       │  Target Group   │            │
│    │   (Primary)     │       │  (Secondary)    │            │
│    │  Port 80        │       │  Port 8080      │            │
│    └────────┬────────┘       └────────┬────────┘            │
│             │                         │                      │
│             └──────────┬──────────────┘                      │
│                        │                                     │
│    ┌───────────────────┴────────────────────────┐           │
│    │      Auto Scaling Group                    │           │
│    │   Min: 2, Max: 8, Desired: 2              │           │
│    │                                            │           │
│    │   ┌────────────────┐  ┌────────────────┐  │           │
│    │   │  AZ us-east-1a │  │  AZ us-east-1b │  │           │
│    │   │                │  │                │  │           │
│    │   │  ┌──────────┐  │  │  ┌──────────┐  │  │           │
│    │   │  │ EC2 Web  │  │  │  │ EC2 Web  │  │  │           │
│    │   │  │ Instance │  │  │  │ Instance │  │  │           │
│    │   │  └──────────┘  │  │  └──────────┘  │  │           │
│    │   │                │  │                │  │           │
│    │   │  Public Subnet │  │  Public Subnet │  │           │
│    │   │  10.0.1.0/24  │  │  10.0.2.0/24  │  │           │
│    │   └────────────────┘  └────────────────┘  │           │
│    └────────────────────────────────────────────┘           │
│                                                               │
│    Scaling Metrics:                                          │
│    - ALB Request Count per Target > 1000                    │
│    - ALB Target Response Time > 2 seconds                   │
└───────────────────────────────────────────────────────────────┘
```

## Key Concepts

### Application Load Balancer (ALB)

**Features:**
- Layer 7 (HTTP/HTTPS) load balancing
- Content-based routing (path, host, headers, query strings)
- WebSocket and HTTP/2 support
- Native IPv6 support
- Integration with AWS WAF
- Request tracing with X-Amzn-Trace-Id header

**Components:**
- **Listeners:** Check for connection requests (HTTP:80, HTTPS:443)
- **Target Groups:** Route requests to registered targets
- **Rules:** Determine how to route requests
- **Health Checks:** Monitor target health

### Target Groups

**Target Types:**
- Instance (EC2 instances)
- IP addresses (containers, on-premises)
- Lambda functions
- Application Load Balancer (ALB chaining)

**Health Check Parameters:**
- Protocol: HTTP/HTTPS
- Path: /health, /index.html
- Interval: 5-300 seconds
- Timeout: 2-120 seconds
- Healthy/Unhealthy thresholds: 2-10 consecutive checks

### Sticky Sessions

**Types:**
- **Duration-based:** ALB generates cookie (AWSALB)
- **Application-based:** Uses application cookie

**Use Cases:**
- Session state stored locally on instances
- User shopping carts
- WebSocket connections

### SSL/TLS Termination

**Benefits:**
- Offload encryption/decryption from backend
- Centralized certificate management
- Support for SNI (multiple certificates)
- Integration with ACM for free certificates

## Prerequisites

- AWS Account
- AWS CLI configured
- Domain name (optional, for SSL)
- Basic understanding of HTTP/HTTPS

## Deployment Options

### Option 1: CloudFormation (Recommended)

```bash
cd lab-07-alb-asg

# Deploy the stack
aws cloudformation create-stack \
  --stack-name lab07-alb-asg \
  --template-body file://cloudformation/template.yaml \
  --parameters ParameterKey=EnvironmentName,ParameterValue=Lab07 \
  --capabilities CAPABILITY_IAM \
  --region us-east-1

# Wait for completion (7-12 minutes)
aws cloudformation wait stack-create-complete \
  --stack-name lab07-alb-asg \
  --region us-east-1

# Get outputs including ALB DNS name
aws cloudformation describe-stacks \
  --stack-name lab07-alb-asg \
  --query 'Stacks[0].Outputs' \
  --region us-east-1
```

### Option 2: Terraform

```bash
cd lab-07-alb-asg/terraform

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
cd lab-07-alb-asg
./scripts/deploy.sh
```

## Testing & Validation

```bash
# Run comprehensive tests
./scripts/test.sh

# Expected validations:
# ✓ ALB created and active
# ✓ Target group configured with health checks
# ✓ Auto Scaling Group integrated with ALB
# ✓ Instances registered as healthy targets
# ✓ ALB DNS resolves and responds
# ✓ Traffic distributed across instances
# ✓ Health checks passing
# ✓ Sticky sessions working (if enabled)
```

## Manual Testing Steps

### 1. Get ALB DNS Name

```bash
ALB_DNS=$(aws cloudformation describe-stacks \
  --stack-name lab07-alb-asg \
  --region us-east-1 \
  --query 'Stacks[0].Outputs[?OutputKey==`LoadBalancerDNS`].OutputValue' \
  --output text)

echo "ALB DNS: $ALB_DNS"
```

### 2. Test Load Balancer

```bash
# Test HTTP endpoint
curl http://$ALB_DNS

# Test multiple times to see load distribution
for i in {1..10}; do
  curl -s http://$ALB_DNS | grep "Instance ID"
done
```

### 3. Test Health Checks

```bash
# Get target group ARN
TG_ARN=$(aws cloudformation describe-stacks \
  --stack-name lab07-alb-asg \
  --region us-east-1 \
  --query 'Stacks[0].Outputs[?OutputKey==`TargetGroupARN`].OutputValue' \
  --output text)

# Check target health
aws elbv2 describe-target-health \
  --target-group-arn $TG_ARN \
  --region us-east-1
```

### 4. Test Sticky Sessions

```bash
# Test with cookie persistence
for i in {1..5}; do
  curl -c cookies.txt -b cookies.txt http://$ALB_DNS | grep "Instance ID"
done

# Should see same instance ID if sticky sessions enabled
```

### 5. Simulate Instance Failure

```bash
# Get one instance ID
INSTANCE_ID=$(aws ec2 describe-instances \
  --filters "Name=tag:aws:autoscaling:groupName,Values=*Lab07*" \
            "Name=instance-state-name,Values=running" \
  --query 'Reservations[0].Instances[0].InstanceId' \
  --output text)

# Stop the instance
aws ec2 stop-instances --instance-ids $INSTANCE_ID

# Watch ALB remove unhealthy target and ASG replace instance
watch -n 5 "aws elbv2 describe-target-health --target-group-arn $TG_ARN"
```

### 6. Load Testing

```bash
# Install apache bench (if not installed)
# sudo yum install httpd-tools -y

# Generate load
ab -n 10000 -c 100 http://$ALB_DNS/

# Monitor CloudWatch metrics
aws cloudwatch get-metric-statistics \
  --namespace AWS/ApplicationELB \
  --metric-name TargetResponseTime \
  --dimensions Name=LoadBalancer,Value=app/Lab07-ALB/* \
  --start-time $(date -u -d '10 minutes ago' +%Y-%m-%dT%H:%M:%S) \
  --end-time $(date -u +%Y-%m-%dT%H:%M:%S) \
  --period 60 \
  --statistics Average
```

## Cost Estimation

```bash
# Run cost calculator
python3 cost-calculator/estimate.py

# Expected monthly cost: ~$35-50
# Breakdown:
# - Application Load Balancer: ~$16.20/month (base) + $0.008/LCU-hour
# - 2x t3.micro instances: ~$6.14/month each
# - Data processing (LCU): ~$5-15/month depending on traffic
# - CloudWatch: ~$0.30/month for custom metrics
#
# LCU Dimensions:
# - New connections per second
# - Active connections per minute
# - Processed bytes
# - Rule evaluations
#
# Cost optimization:
# - Use ALB with multiple applications (shared cost)
# - Monitor LCU usage and optimize
# - Use caching to reduce backend requests
```

## Cleanup

```bash
# Option 1: Automated cleanup
./scripts/cleanup.sh

# Option 2: CloudFormation
aws cloudformation delete-stack --stack-name lab07-alb-asg

# Option 3: Terraform
cd terraform
terraform destroy -auto-approve
```

## Common Issues & Troubleshooting

### Issue: Targets marked as unhealthy
**Solutions:**
- Verify security group allows traffic from ALB
- Check health check path exists (e.g., /health, /index.html)
- Ensure application responds within timeout period
- Review health check logs in application

### Issue: Cannot access ALB
**Solution:**
- Verify ALB security group allows inbound HTTP/HTTPS
- Check ALB is internet-facing (not internal)
- Ensure subnets have route to Internet Gateway
- Wait for ALB to become active (2-3 minutes)

### Issue: Traffic not distributed evenly
**Explanation:**
- ALB uses least outstanding requests algorithm
- Connection draining affects distribution
- Sticky sessions keep traffic to same instance

### Issue: SSL certificate errors
**Solution:**
- Ensure certificate is validated in ACM
- Verify certificate domain matches ALB DNS or custom domain
- Check certificate is in same region as ALB

## Key Takeaways for SAA-C03 Exam

1. **ALB vs NLB vs CLB:**
   - ALB: Layer 7, HTTP/HTTPS, content-based routing
   - NLB: Layer 4, TCP/UDP/TLS, extreme performance
   - CLB: Legacy, supports both Layer 4 and 7

2. **ALB Features:**
   - Path-based routing (/api → backend, /images → S3)
   - Host-based routing (api.example.com vs www.example.com)
   - Query string routing
   - HTTP header routing
   - Integration with AWS WAF, Cognito, OIDC

3. **Target Groups:**
   - Multiple target groups per ALB
   - Different health checks per target group
   - Deregistration delay (connection draining): 0-3600 seconds

4. **Health Checks:**
   - Essential for high availability
   - ALB only routes to healthy targets
   - ASG uses ALB health checks for instance replacement

5. **Sticky Sessions:**
   - Maintain state on instances
   - Can cause uneven distribution
   - Consider stateless design with external session store (ElastiCache, DynamoDB)

6. **SSL/TLS Best Practices:**
   - Use ACM for certificate management
   - Enable HTTP to HTTPS redirect
   - Use security policies for encryption standards
   - SNI for multiple certificates

7. **Monitoring:**
   - CloudWatch metrics: RequestCount, TargetResponseTime, HealthyHostCount
   - Access logs to S3 for detailed analysis
   - Request tracing for debugging

## Advanced Scenarios

### Scenario 1: Blue/Green Deployment
- Create two target groups (blue and green)
- Use weighted routing to shift traffic
- Gradual cutover from old to new version

### Scenario 2: Multi-Path Routing
```
/api/*      → API backend instances
/images/*   → S3 bucket (redirect)
/admin/*    → Admin instances (different security)
/*          → Default web servers
```

### Scenario 3: Authentication
- Integrate with Amazon Cognito
- OIDC/SAML authentication at ALB
- Offload auth from application

## Next Steps

- **Lab 08:** Deploy containerized applications with ECS and ALB
- **Lab 09:** Use ALB Ingress Controller with EKS
- **Advanced:** Implement AWS WAF rules for security

## Additional Resources

- [Application Load Balancer](https://docs.aws.amazon.com/elasticloadbalancing/latest/application/)
- [Target Groups](https://docs.aws.amazon.com/elasticloadbalancing/latest/application/load-balancer-target-groups.html)
- [Health Checks](https://docs.aws.amazon.com/elasticloadbalancing/latest/application/target-group-health-checks.html)
- [ALB Routing](https://docs.aws.amazon.com/elasticloadbalancing/latest/application/load-balancer-listeners.html)
- [Sticky Sessions](https://docs.aws.amazon.com/elasticloadbalancing/latest/application/sticky-sessions.html)

## Practice Questions

See `exam-questions/questions.md` for 10 SAA-C03 practice questions related to this lab.
