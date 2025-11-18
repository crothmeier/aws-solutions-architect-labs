# Lab 02: Multi-Tier VPC with NAT Gateway and Bastion Host

**Difficulty:** Intermediate
**Estimated Time:** 60 minutes
**Cost:** ~$3-4/month (with NAT Gateway ~$32-35/month if left running 24/7)

## Objectives

By completing this lab, you will:

1. Build upon Lab 01's VPC foundation
2. Deploy NAT Gateway for private subnet internet access
3. Implement Bastion Host for secure SSH access to private instances
4. Understand cost implications of NAT Gateway vs NAT Instance
5. Configure proper security group rules for multi-tier architecture
6. Learn high availability patterns for NAT Gateways

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────────────┐
│                         VPC (10.0.0.0/16)                               │
│                                                                         │
│  ┌──────────────────────────┐      ┌──────────────────────────┐       │
│  │   AZ us-east-1a          │      │   AZ us-east-1b          │       │
│  │                          │      │                          │       │
│  │  ┌────────────────────┐  │      │  ┌────────────────────┐  │       │
│  │  │ Public Subnet      │  │      │  │ Public Subnet      │  │       │
│  │  │ 10.0.1.0/24       │  │      │  │ 10.0.2.0/24       │  │       │
│  │  │                    │  │      │  │                    │  │       │
│  │  │  Bastion Host      │  │      │  │  NAT Gateway      │  │       │
│  │  │  NAT Gateway       │  │      │  │  (HA)             │  │       │
│  │  └────────┬───────────┘  │      │  └────────┬───────────┘  │       │
│  │           │              │      │           │              │       │
│  │  ┌────────▼───────────┐  │      │  ┌────────▼───────────┐  │       │
│  │  │ Private Subnet     │  │      │  │ Private Subnet     │  │       │
│  │  │ 10.0.11.0/24      │  │      │  │ 10.0.12.0/24      │  │       │
│  │  │                    │  │      │  │                    │  │       │
│  │  │  App Server        │  │      │  │  App Server        │  │       │
│  │  │  (can download     │  │      │  │  (can download     │  │       │
│  │  │   from internet)   │  │      │  │   from internet)   │  │       │
│  │  └────────────────────┘  │      │  └────────────────────┘  │       │
│  └──────────────────────────┘      └──────────────────────────┘       │
│           │                             │                             │
│           └──────────┬──────────────────┘                             │
│                      │                                                │
│              ┌───────▼────────┐                                       │
│              │ Internet       │                                       │
│              │ Gateway        │                                       │
│              └───────┬────────┘                                       │
└──────────────────────┼─────────────────────────────────────────────────┘
                       │
                       ▼
                   Internet
```

## Key Concepts

### NAT Gateway
- **Managed service** for outbound internet connectivity from private subnets
- Highly available within a single AZ
- Supports 5 Gbps bandwidth, auto-scales to 45 Gbps
- Charged per hour (~$0.045/hour) + data processing (~$0.045/GB)
- **Cost:** ~$32/month if running 24/7 per NAT Gateway

### NAT Gateway vs NAT Instance

| Feature | NAT Gateway | NAT Instance |
|---------|-------------|--------------|
| Availability | Highly available in AZ | Use script for failover |
| Bandwidth | Up to 45 Gbps | Depends on instance type |
| Maintenance | Managed by AWS | Managed by you |
| Security Groups | Cannot be associated | Can use security groups |
| Bastion Host | Cannot be used as bastion | Can be used as bastion |
| **Cost** | ~$32/month + data | ~$7.50/month (t3.micro) |

### Bastion Host (Jump Box)
- EC2 instance in public subnet for SSH access
- Only entry point to private instances
- Should have restricted security group (your IP only)
- Session Manager (SSM) is modern alternative (covered in advanced labs)

### High Availability Pattern
- Deploy NAT Gateway in each AZ
- Each private subnet routes to NAT Gateway in same AZ
- Prevents single point of failure

## Prerequisites

- Completed Lab 01 or understand VPC basics
- AWS Account
- AWS CLI configured
- SSH key pair for EC2 access

## Deployment Options

### Option 1: CloudFormation (Recommended)

```bash
cd lab-02-multi-tier-vpc

# Deploy using CloudFormation
aws cloudformation create-stack \
  --stack-name lab02-multi-tier-vpc \
  --template-body file://cloudformation/template.yaml \
  --parameters \
    ParameterKey=EnvironmentName,ParameterValue=Lab02 \
    ParameterKey=KeyPairName,ParameterValue=your-key-name \
  --region us-east-1

# Wait for completion
aws cloudformation wait stack-create-complete \
  --stack-name lab02-multi-tier-vpc \
  --region us-east-1

# Get outputs
aws cloudformation describe-stacks \
  --stack-name lab02-multi-tier-vpc \
  --query 'Stacks[0].Outputs' \
  --region us-east-1
```

### Option 2: Terraform

```bash
cd lab-02-multi-tier-vpc/terraform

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
cd lab-02-multi-tier-vpc
./scripts/deploy.sh
```

## Testing & Validation

```bash
# Run validation tests
./scripts/test.sh

# Expected validations:
# ✓ VPC and subnets created
# ✓ NAT Gateways deployed in each AZ
# ✓ Bastion host accessible
# ✓ Private instances can reach internet via NAT
# ✓ Private instances NOT directly accessible from internet
# ✓ Can SSH to private instances via bastion
```

## Manual Verification Steps

### 1. Test Bastion Host Access

```bash
# Get bastion host public IP from stack outputs
BASTION_IP=$(aws cloudformation describe-stacks \
  --stack-name lab02-multi-tier-vpc \
  --query 'Stacks[0].Outputs[?OutputKey==`BastionHostPublicIP`].OutputValue' \
  --output text)

# SSH to bastion host
ssh -i your-key.pem ec2-user@$BASTION_IP
```

### 2. Test Private Instance Internet Access via NAT

```bash
# From bastion host, SSH to private instance
PRIVATE_IP=$(aws cloudformation describe-stacks \
  --stack-name lab02-multi-tier-vpc \
  --query 'Stacks[0].Outputs[?OutputKey==`PrivateInstance1IP`].OutputValue' \
  --output text)

ssh ec2-user@$PRIVATE_IP

# Test internet connectivity (should work via NAT Gateway)
curl -I https://www.amazon.com
ping -c 4 8.8.8.8

# Verify instance cannot be reached from internet
# (This should fail from your local machine)
ssh ec2-user@$PRIVATE_IP  # Should timeout/fail
```

### 3. Verify NAT Gateway Routing

```bash
# Check private subnet route table
aws ec2 describe-route-tables \
  --filters "Name=tag:Name,Values=*Private-RT-AZ1" \
  --query 'RouteTables[0].Routes'

# Should show route: 0.0.0.0/0 -> NAT Gateway
```

### 4. Test High Availability

```bash
# Verify NAT Gateway in each AZ
aws ec2 describe-nat-gateways \
  --filter "Name=state,Values=available" \
  --query 'NatGateways[*].[NatGatewayId,SubnetId,State]'
```

## Cost Estimation

```bash
# Run cost calculator
python3 cost-calculator/estimate.py

# Expected monthly cost breakdown:
# - VPC components: Free
# - 2x NAT Gateways: ~$65/month (MOST EXPENSIVE)
# - 1x Bastion Host (t3.micro): ~$7.50/month
# - 2x Private Instances (t3.micro): ~$15/month
# - Data processing: ~$2-5/month
# Total: ~$90-95/month if left running 24/7
#
# COST OPTIMIZATION: Deploy only when needed!
# - 2-hour study session: ~$0.25
```

### Cost-Saving Alternatives

**Option 1: Single NAT Gateway (not HA)**
- Deploy only 1 NAT Gateway in AZ1
- Both private subnets route through it
- Saves ~$32/month
- **Trade-off:** No high availability

**Option 2: NAT Instance**
- Use t3.micro as NAT instance
- ~$7.50/month vs $32/month
- **Trade-off:** Manual management, lower bandwidth

**Option 3: No NAT (for lab purposes)**
- Use VPC endpoints for AWS services
- Use bastion host for package installs
- **Free** but limited functionality

## Cleanup

**IMPORTANT:** NAT Gateways are expensive! Clean up immediately after lab.

```bash
# Option 1: Automated cleanup
./scripts/cleanup.sh

# Option 2: CloudFormation
aws cloudformation delete-stack --stack-name lab02-multi-tier-vpc

# Option 3: Terraform
cd terraform
terraform destroy -auto-approve

# Verify NAT Gateways are deleted (they take 5-10 minutes)
aws ec2 describe-nat-gateways \
  --filter "Name=state,Values=pending,available"
```

## Common Issues & Troubleshooting

### Issue: High AWS bill
**Solution:** Ensure NAT Gateways are deleted. They charge per hour even if not used.

```bash
# Check for orphaned NAT Gateways
aws ec2 describe-nat-gateways \
  --filter "Name=state,Values=available"

# Delete if found
aws ec2 delete-nat-gateway --nat-gateway-id nat-xxxxx
```

### Issue: Cannot SSH to bastion host
**Solution:**
- Check security group allows SSH from your IP
- Verify key pair is correct
- Ensure bastion has public IP

### Issue: Private instance cannot reach internet
**Solution:**
- Verify NAT Gateway is in "available" state
- Check private route table has route to NAT Gateway
- Verify security groups allow outbound traffic

### Issue: Cannot SSH from bastion to private instance
**Solution:**
- Copy SSH key to bastion host (or use SSH agent forwarding)
- Verify security groups allow SSH between instances

```bash
# SSH agent forwarding (recommended)
ssh-add your-key.pem
ssh -A ec2-user@$BASTION_IP
```

## Key Takeaways for SAA-C03 Exam

1. **NAT Gateway:** Managed, HA service for outbound internet from private subnets
2. **NAT Gateway Pricing:** Per hour + data processing (~$32/month minimum)
3. **High Availability:** Deploy NAT Gateway in each AZ
4. **NAT Gateway vs NAT Instance:** Gateway is managed but expensive; Instance is cheaper but requires management
5. **Bastion Host:** Jump box in public subnet for secure access to private resources
6. **Security Best Practice:** Restrict bastion security group to known IPs only
7. **Routing:** Private subnets route 0.0.0.0/0 to NAT Gateway (not Internet Gateway)
8. **Elastic IP:** NAT Gateway requires Elastic IP

## Advanced Topics

### Using Systems Manager Session Manager instead of Bastion
- No need for SSH keys or bastion hosts
- Audit logging built-in
- No inbound security group rules needed
- Covered in Lab 15

### VPC Endpoints as NAT alternative
- For AWS services (S3, DynamoDB)
- No data processing charges
- Better security (traffic stays in AWS network)
- Covered in Lab 11

## Next Steps

- **Lab 03:** Connect multiple VPCs using VPC Peering and Transit Gateway
- **Lab 04:** Set up Site-to-Site VPN for hybrid connectivity
- **Lab 05:** Deep dive into Security Groups and NACLs

## Additional Resources

- [NAT Gateways](https://docs.aws.amazon.com/vpc/latest/userguide/vpc-nat-gateway.html)
- [NAT Gateway Pricing](https://aws.amazon.com/vpc/pricing/)
- [Bastion Host Best Practices](https://aws.amazon.com/blogs/security/)
- [VPC Routing](https://docs.aws.amazon.com/vpc/latest/userguide/VPC_Route_Tables.html)

## Practice Questions

See `exam-questions/questions.md` for 10 SAA-C03 practice questions related to this lab.
