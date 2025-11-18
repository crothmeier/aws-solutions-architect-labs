# AWS Solutions Architect Associate (SAA-C03) Hands-On Labs

[![Validate Templates](https://github.com/crothmeier/aws-solutions-architect-labs/actions/workflows/validate.yml/badge.svg)](https://github.com/crothmeier/aws-solutions-architect-labs/actions/workflows/validate.yml)

Comprehensive hands-on labs for AWS Solutions Architect Associate (SAA-C03) exam preparation. 25 progressive labs covering key exam domains with real-world scenarios.

## Exam Preparation Timeline

**Target Exam Date:** December 28, 2025 (42 days)
**Recommended Study Plan:** 1-2 labs per day with review time

## Lab Categories

### 🌐 VPC & Networking (Labs 1-5)
Foundation networking concepts critical for the SAA-C03 exam

- **Lab 01:** Basic VPC with Public and Private Subnets
- **Lab 02:** Multi-Tier VPC with NAT Gateway and Bastion Host
- **Lab 03:** VPC Peering and Transit Gateway
- **Lab 04:** VPN and Direct Connect Simulation
- **Lab 05:** Network Security with Security Groups and NACLs

### 💻 Compute: EC2 & EKS (Labs 6-10)
Compute services from basics to container orchestration

- **Lab 06:** EC2 Instance Types, User Data, and Auto Scaling
- **Lab 07:** Application Load Balancer with Auto Scaling Groups
- **Lab 08:** ECS with Fargate - Containerized Applications
- **Lab 09:** EKS Cluster Deployment and Management
- **Lab 10:** EC2 Spot Instances and Mixed Instance Types

### 💾 Storage & Databases (Labs 11-15)
Storage solutions and database services

- **Lab 11:** S3 Bucket Policies, Versioning, and Lifecycle Management
- **Lab 12:** S3 Cross-Region Replication and Transfer Acceleration
- **Lab 13:** RDS Multi-AZ with Read Replicas
- **Lab 14:** DynamoDB with Global Tables and DAX
- **Lab 15:** EBS, EFS, and Storage Gateway Comparison

### ⚡ Serverless & Lambda (Labs 16-20)
Event-driven serverless architectures

- **Lab 16:** Lambda Functions with API Gateway
- **Lab 17:** Lambda with S3 Event Triggers and DynamoDB
- **Lab 18:** Step Functions for Workflow Orchestration
- **Lab 19:** EventBridge with Lambda and SNS Integration
- **Lab 20:** Serverless Web Application (Complete Stack)

### 💰 Cost Optimization (Labs 21-25)
Advanced architectures with cost optimization focus

- **Lab 21:** Cost Monitoring with AWS Cost Explorer and Budgets
- **Lab 22:** Right-Sizing EC2 with Compute Optimizer
- **Lab 23:** S3 Storage Class Analysis and Intelligent-Tiering
- **Lab 24:** Reserved Instances and Savings Plans Strategy
- **Lab 25:** Complete Multi-Tier Application with Cost Optimization

## Difficulty Progression

- **Foundation (Labs 1-10):** Core AWS services and basic architectures
- **Integration (Labs 11-20):** Multi-service integration and advanced features
- **Advanced (Labs 21-25):** Complex architectures with optimization and best practices

## Lab Structure

Each lab includes:

```
lab-XX-name/
├── README.md                    # Lab objectives, architecture diagram, and instructions
├── cloudformation/
│   └── template.yaml           # CloudFormation IaC template
├── terraform/
│   ├── main.tf                 # Terraform alternative
│   ├── variables.tf
│   └── outputs.tf
├── scripts/
│   ├── deploy.sh               # Deployment automation
│   ├── test.sh                 # Validation tests
│   └── cleanup.sh              # Resource cleanup
├── cost-calculator/
│   └── estimate.py             # Cost estimation script
└── exam-questions/
    └── questions.md            # Practice questions (5-10 per lab)
```

## Quick Start

### Prerequisites

- AWS Account with appropriate permissions
- AWS CLI configured (`aws configure`)
- Terraform installed (v1.0+)
- Python 3.8+ for cost calculators
- jq for JSON processing

### Deploy All Labs

```bash
# Clone repository
git clone https://github.com/crothmeier/aws-solutions-architect-labs.git
cd aws-solutions-architect-labs

# Deploy specific lab
cd lab-01-basic-vpc
./scripts/deploy.sh

# Or use CloudFormation directly
aws cloudformation create-stack \
  --stack-name lab01-vpc \
  --template-body file://cloudformation/template.yaml \
  --capabilities CAPABILITY_IAM

# Or use Terraform
cd terraform
terraform init
terraform plan
terraform apply
```

### Cleanup All Resources

```bash
# Cleanup specific lab
cd lab-01-basic-vpc
./scripts/cleanup.sh

# Cleanup ALL labs (use with caution!)
./cleanup-all.sh
```

## Automation Scripts

### Deploy All Labs
```bash
./deploy-all.sh [--region us-east-1] [--labs 1,2,3]
```

### Cleanup All Labs
```bash
./cleanup-all.sh [--region us-east-1] [--labs 1,2,3]
```

### Validate All Templates
```bash
./validate-templates.sh
```

### Cost Estimation
```bash
# Estimate cost for specific lab
cd lab-01-basic-vpc
python3 cost-calculator/estimate.py

# Estimate all labs
./estimate-all-costs.sh
```

## Study Recommendations

### Week 1-2 (Days 1-14)
- Complete Labs 1-10 (Foundation)
- Review practice questions after each lab
- Take notes on key concepts

### Week 3-4 (Days 15-28)
- Complete Labs 11-20 (Integration)
- Build lab variations to deepen understanding
- Review AWS documentation for services used

### Week 5-6 (Days 29-42)
- Complete Labs 21-25 (Advanced)
- Review all practice questions
- Take full-length practice exams
- Final review of weak areas

## SAA-C03 Exam Domains Covered

| Domain | Weight | Labs Covering |
|--------|--------|---------------|
| Domain 1: Design Secure Architectures | 30% | All labs (security focus in 5, 13, 16) |
| Domain 2: Design Resilient Architectures | 26% | Labs 2, 3, 7, 13, 14, 25 |
| Domain 3: Design High-Performing Architectures | 24% | Labs 6-10, 14, 17-20 |
| Domain 4: Design Cost-Optimized Architectures | 20% | Labs 10, 21-25 |

## Cost Management

**Estimated costs per lab:** $0.50 - $5.00 per hour (varies by lab)

**Cost-saving tips:**
- Use AWS Free Tier when possible
- Deploy labs only when actively studying
- Always run cleanup scripts after completing labs
- Monitor costs with AWS Budgets (Lab 21)
- Use t3.micro/t4g.micro instances for testing

**Monthly estimate (if all labs running):** ~$100-200
**Recommended approach:** Deploy → Study → Cleanup = $10-20/month

## Additional Resources

- [AWS Solutions Architect Associate Official Page](https://aws.amazon.com/certification/certified-solutions-architect-associate/)
- [AWS Well-Architected Framework](https://aws.amazon.com/architecture/well-architected/)
- [AWS Free Tier](https://aws.amazon.com/free/)
- [AWS Pricing Calculator](https://calculator.aws/)

## Practice Questions

Each lab includes 5-10 practice questions. Total: **125+ practice questions** aligned with SAA-C03 exam format.

## Contributing

Found an issue or want to improve a lab?
- Open an issue
- Submit a pull request
- Share feedback

## License

MIT License - See LICENSE file for details

## Disclaimer

These labs are for educational purposes. You are responsible for any AWS costs incurred. Always cleanup resources after use.

---

**Last Updated:** November 2025
**Exam Version:** SAA-C03
**AWS Services Covered:** 25+ core services
