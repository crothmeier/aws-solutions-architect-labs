# Lab 01: Basic VPC with Public and Private Subnets

**Difficulty:** Foundation
**Estimated Time:** 45 minutes
**Cost:** ~$0.50/hour

## Objectives

By completing this lab, you will:

1. Understand VPC fundamentals and CIDR blocks
2. Create public and private subnets across multiple AZs
3. Configure Internet Gateway for public internet access
4. Set up route tables for subnet routing
5. Deploy EC2 instances in public and private subnets
6. Understand the foundation of AWS networking architecture

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                    VPC (10.0.0.0/16)                            │
│                                                                 │
│  ┌──────────────────────┐      ┌──────────────────────┐       │
│  │   AZ us-east-1a      │      │   AZ us-east-1b      │       │
│  │                      │      │                      │       │
│  │  ┌────────────────┐  │      │  ┌────────────────┐  │       │
│  │  │ Public Subnet  │  │      │  │ Public Subnet  │  │       │
│  │  │ 10.0.1.0/24   │◄─┼──────┼─►│ 10.0.2.0/24   │  │       │
│  │  │                │  │      │  │                │  │       │
│  │  │  EC2 (Web)     │  │      │  │  EC2 (Web)     │  │       │
│  │  └────────┬───────┘  │      │  └────────┬───────┘  │       │
│  │           │          │      │           │          │       │
│  │  ┌────────┴───────┐  │      │  ┌────────┴───────┐  │       │
│  │  │ Private Subnet │  │      │  │ Private Subnet │  │       │
│  │  │ 10.0.11.0/24  │  │      │  │ 10.0.12.0/24  │  │       │
│  │  │                │  │      │  │                │  │       │
│  │  │  EC2 (App)     │  │      │  │  EC2 (App)     │  │       │
│  │  └────────────────┘  │      │  └────────────────┘  │       │
│  └──────────────────────┘      └──────────────────────┘       │
│           │                             │                     │
│           └──────────┬──────────────────┘                     │
│                      │                                        │
│              ┌───────▼────────┐                               │
│              │ Internet       │                               │
│              │ Gateway        │                               │
│              └───────┬────────┘                               │
└──────────────────────┼─────────────────────────────────────────┘
                       │
                       ▼
                   Internet
```

## Key Concepts

### VPC (Virtual Private Cloud)
- Logically isolated network in AWS
- Full control over IP address range
- Spans all AZs in a region

### CIDR Block
- **VPC CIDR:** 10.0.0.0/16 (65,536 IPs)
- **Public Subnets:** 10.0.1.0/24, 10.0.2.0/24 (256 IPs each)
- **Private Subnets:** 10.0.11.0/24, 10.0.12.0/24 (256 IPs each)

### Internet Gateway
- Allows communication between VPC and internet
- Horizontally scaled, redundant, highly available
- One per VPC

### Route Tables
- **Public Route Table:** Routes 0.0.0.0/0 to Internet Gateway
- **Private Route Table:** No internet route (isolated)

## Prerequisites

- AWS Account
- AWS CLI configured
- Basic understanding of networking concepts

## Deployment Options

### Option 1: CloudFormation (Recommended for Beginners)

```bash
cd lab-01-basic-vpc

# Deploy using CloudFormation
aws cloudformation create-stack \
  --stack-name lab01-basic-vpc \
  --template-body file://cloudformation/template.yaml \
  --parameters ParameterKey=EnvironmentName,ParameterValue=Lab01 \
  --region us-east-1

# Wait for completion
aws cloudformation wait stack-create-complete \
  --stack-name lab01-basic-vpc \
  --region us-east-1

# Get outputs
aws cloudformation describe-stacks \
  --stack-name lab01-basic-vpc \
  --query 'Stacks[0].Outputs' \
  --region us-east-1
```

### Option 2: Terraform

```bash
cd lab-01-basic-vpc/terraform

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
cd lab-01-basic-vpc
./scripts/deploy.sh
```

## Testing & Validation

```bash
# Run validation tests
./scripts/test.sh

# Expected validations:
# ✓ VPC created with correct CIDR
# ✓ 2 Public subnets in different AZs
# ✓ 2 Private subnets in different AZs
# ✓ Internet Gateway attached
# ✓ Route tables configured correctly
# ✓ EC2 instances running and reachable
```

## Manual Verification Steps

1. **Verify VPC Creation**
   ```bash
   aws ec2 describe-vpcs --filters "Name=tag:Name,Values=Lab01-VPC"
   ```

2. **Check Subnets**
   ```bash
   aws ec2 describe-subnets --filters "Name=vpc-id,Values=<VPC_ID>"
   ```

3. **Test Connectivity**
   - SSH into public EC2 instance (should work)
   - Try to reach private EC2 from public EC2 (should work via private IP)
   - Try to SSH directly to private EC2 from internet (should fail)

4. **Verify Route Tables**
   ```bash
   aws ec2 describe-route-tables --filters "Name=vpc-id,Values=<VPC_ID>"
   ```

## Cost Estimation

```bash
# Run cost calculator
python3 cost-calculator/estimate.py

# Expected monthly cost: ~$15-20
# - VPC: Free
# - Internet Gateway: Free
# - 4x t3.micro EC2 instances: ~$6.72/month each (on-demand)
# - Data transfer: ~$1-2/month
```

## Cleanup

```bash
# Option 1: Automated cleanup
./scripts/cleanup.sh

# Option 2: CloudFormation
aws cloudformation delete-stack --stack-name lab01-basic-vpc

# Option 3: Terraform
cd terraform
terraform destroy -auto-approve
```

## Common Issues & Troubleshooting

### Issue: Stack fails to create
**Solution:** Check AWS service quotas and region availability

### Issue: Cannot connect to public EC2
**Solution:** Verify security group allows SSH (port 22) from your IP

### Issue: Private EC2 not reachable from public EC2
**Solution:** Check security groups allow traffic between subnets

## Key Takeaways for SAA-C03 Exam

1. **VPC Basics:** Understand CIDR notation and IP addressing
2. **Subnets:** Know the difference between public and private subnets
3. **Internet Gateway:** Required for public internet access (one-to-one with VPC)
4. **Route Tables:** Control traffic routing within VPC
5. **High Availability:** Always deploy across multiple AZs
6. **Security:** Use security groups and NACLs (covered in Lab 05)

## Next Steps

- **Lab 02:** Add NAT Gateway for private subnet internet access
- **Lab 05:** Implement network security with Security Groups and NACLs
- **Lab 03:** Connect multiple VPCs using VPC Peering

## Additional Resources

- [AWS VPC Documentation](https://docs.aws.amazon.com/vpc/)
- [VPC CIDR Blocks](https://docs.aws.amazon.com/vpc/latest/userguide/VPC_Subnets.html#VPC_Sizing)
- [Internet Gateway](https://docs.aws.amazon.com/vpc/latest/userguide/VPC_Internet_Gateway.html)

## Practice Questions

See `exam-questions/questions.md` for 10 SAA-C03 practice questions related to this lab.
