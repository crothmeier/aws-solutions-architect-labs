# Lab 21: Cost Monitoring with AWS Cost Explorer and Budgets

**Difficulty:** Intermediate
**Estimated Time:** 60 minutes
**Cost:** ~$2-5/month (Budget alerts and SNS notifications)

## Objectives

By completing this lab, you will:

1. Set up AWS Budgets with email and SNS notifications
2. Create custom cost allocation tags for resource tracking
3. Configure CloudWatch billing alarms
4. Use AWS Cost Explorer API for automated reporting
5. Implement a comprehensive cost monitoring strategy
6. Create budget alerts for different cost thresholds
7. Understand AWS Cost Management tools

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────────┐
│                        AWS Account                                  │
│                                                                     │
│  ┌───────────────────────────────────────────────────────────────┐ │
│  │                    AWS Cost Explorer                          │ │
│  │  • Historical cost analysis                                   │ │
│  │  • Cost forecasting                                          │ │
│  │  • Custom reports with filters                               │ │
│  └──────────────────┬────────────────────────────────────────────┘ │
│                     │                                              │
│  ┌──────────────────▼──────────────────────────────────────────┐  │
│  │                  AWS Budgets                                 │  │
│  │  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │  │
│  │  │   Monthly    │  │   Service    │  │   Project    │      │  │
│  │  │   Budget     │  │   Budget     │  │   Budget     │      │  │
│  │  │   $100       │  │   EC2: $50   │  │   Lab: $20   │      │  │
│  │  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘      │  │
│  │         │                  │                  │              │  │
│  │         └──────────────────┼──────────────────┘              │  │
│  │                            │                                 │  │
│  │                    ┌───────▼────────┐                        │  │
│  │                    │  SNS Topic     │                        │  │
│  │                    │  Budget Alerts │                        │  │
│  │                    └───────┬────────┘                        │  │
│  └────────────────────────────┼─────────────────────────────────┘  │
│                                │                                    │
│  ┌─────────────────────────────▼──────────────────────────────┐   │
│  │              CloudWatch Billing Alarms                      │   │
│  │  • Threshold: $50 (Warning)                                 │   │
│  │  • Threshold: $100 (Critical)                               │   │
│  │  • Threshold: $150 (Emergency)                              │   │
│  └─────────────────────────┬───────────────────────────────────┘   │
│                            │                                        │
│                    ┌───────▼────────┐                              │
│                    │  SNS Topic     │                              │
│                    │  CloudWatch    │                              │
│                    └───────┬────────┘                              │
│                            │                                        │
│  ┌─────────────────────────▼──────────────────────────────────┐   │
│  │              Email Notifications                            │   │
│  │  • Budget alerts (forecasted & actual)                      │   │
│  │  • CloudWatch alarms                                        │   │
│  │  • Daily/Weekly cost reports                                │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  ┌──────────────────────────────────────────────────────────────┐  │
│  │          Cost Allocation Tags                                │  │
│  │  • Environment: Production/Development/Testing               │  │
│  │  • Project: Lab21/WebApp/Database                           │  │
│  │  • Owner: TeamA/TeamB                                        │  │
│  │  • CostCenter: Engineering/Marketing                         │  │
│  └──────────────────────────────────────────────────────────────┘  │
│                                                                     │
│  ┌──────────────────────────────────────────────────────────────┐  │
│  │          Lambda Functions                                    │  │
│  │  • Daily cost report generator                               │  │
│  │  • Weekly cost summary                                       │  │
│  │  • Anomaly detection                                         │  │
│  └──────────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────────┘
```

## Key Concepts

### AWS Budgets
- Set custom budgets for costs and usage
- Receive alerts when exceeding or forecasted to exceed thresholds
- Support for different budget types: cost, usage, reservation, savings plans
- Multiple notification thresholds (50%, 80%, 100%, 120%)

### Cost Allocation Tags
- User-defined tags for cost tracking and allocation
- Must be activated in Billing console
- Takes 24 hours to appear in Cost Explorer
- Used for detailed cost breakdowns by project, team, environment

### CloudWatch Billing Alarms
- Monitor estimated charges in CloudWatch
- Only available in us-east-1 region
- Uses billing metrics published every 4 hours
- Complementary to AWS Budgets

### Cost Explorer
- Visualize and analyze costs and usage
- Filter by service, tag, account, region
- Create custom reports and save them
- Forecast future costs based on historical data

## Prerequisites

- AWS Account with billing access
- Email address for notifications
- AWS CLI configured
- IAM permissions for Budgets, Cost Explorer, CloudWatch

## Deployment Options

### Option 1: CloudFormation (Recommended)

```bash
cd lab-21-cost-monitoring

# Deploy using CloudFormation
aws cloudformation create-stack \
  --stack-name lab21-cost-monitoring \
  --template-body file://cloudformation/template.yaml \
  --parameters \
    ParameterKey=EmailAddress,ParameterValue=your-email@example.com \
    ParameterKey=MonthlyBudgetLimit,ParameterValue=100 \
  --capabilities CAPABILITY_IAM \
  --region us-east-1

# Wait for completion
aws cloudformation wait stack-create-complete \
  --stack-name lab21-cost-monitoring \
  --region us-east-1

# Confirm SNS subscription (check your email)
```

### Option 2: Terraform

```bash
cd lab-21-cost-monitoring/terraform

# Initialize Terraform
terraform init

# Review plan
terraform plan -var="email_address=your-email@example.com"

# Apply configuration
terraform apply -auto-approve \
  -var="email_address=your-email@example.com" \
  -var="monthly_budget_limit=100"

# Confirm SNS subscription
```

### Option 3: Automated Script

```bash
cd lab-21-cost-monitoring
./scripts/deploy.sh
```

## Testing & Validation

```bash
# Run validation tests
./scripts/test.sh

# Expected validations:
# ✓ AWS Budgets created successfully
# ✓ SNS topics configured
# ✓ CloudWatch alarms created
# ✓ Cost allocation tags activated
# ✓ Lambda functions deployed
# ✓ Email subscriptions confirmed
```

## Manual Verification Steps

1. **Verify Budgets**
   ```bash
   aws budgets describe-budgets --account-id $(aws sts get-caller-identity --query Account --output text)
   ```

2. **Check CloudWatch Alarms**
   ```bash
   aws cloudwatch describe-alarms --region us-east-1 | grep -A 5 "BillingAlarm"
   ```

3. **List SNS Topics**
   ```bash
   aws sns list-topics --region us-east-1 | grep cost
   ```

4. **View Cost Explorer Data (requires manual console access)**
   - Navigate to AWS Cost Management Console
   - Open Cost Explorer
   - View costs by service, tag, and time period

5. **Test Budget Alerts**
   - Create test resources to trigger budget threshold
   - Wait for email notification

## Using Cost Explorer API

```bash
# Get cost and usage for last 30 days
aws ce get-cost-and-usage \
  --time-period Start=$(date -d '30 days ago' +%Y-%m-%d),End=$(date +%Y-%m-%d) \
  --granularity MONTHLY \
  --metrics BlendedCost \
  --group-by Type=DIMENSION,Key=SERVICE

# Get cost forecast
aws ce get-cost-forecast \
  --time-period Start=$(date +%Y-%m-%d),End=$(date -d '+30 days' +%Y-%m-%d) \
  --granularity MONTHLY \
  --metric BLENDED_COST

# Get cost by tags
aws ce get-cost-and-usage \
  --time-period Start=$(date -d '30 days ago' +%Y-%m-%d),End=$(date +%Y-%m-%d) \
  --granularity MONTHLY \
  --metrics BlendedCost \
  --group-by Type=TAG,Key=Environment
```

## Cost Estimation

```bash
# Run cost calculator
python3 cost-calculator/estimate.py

# Expected monthly cost: ~$2-5
# - AWS Budgets: $0.02 per budget per day (2 budgets = ~$1.20/month)
# - SNS notifications: $0.50 per million requests (minimal)
# - CloudWatch alarms: $0.10 per alarm per month (~$0.30)
# - Lambda executions: Free tier covers typical usage
# - Cost Explorer API: First 100 requests free, then minimal cost
```

## Budget Alert Thresholds

This lab configures multiple budget types:

1. **Monthly Account Budget**
   - Total: $100/month
   - Alerts at: 50% ($50), 80% ($80), 100% ($100), 120% ($120)

2. **EC2 Service Budget**
   - Total: $50/month
   - Alerts at: 80% ($40), 100% ($50)

3. **Project-based Budget (Tag: Project=Lab21)**
   - Total: $20/month
   - Alerts at: 90% ($18), 100% ($20)

## Cleanup

```bash
# Option 1: Automated cleanup
./scripts/cleanup.sh

# Option 2: CloudFormation
aws cloudformation delete-stack --stack-name lab21-cost-monitoring --region us-east-1

# Option 3: Terraform
cd terraform
terraform destroy -auto-approve

# Note: Manually delete budgets if created outside CloudFormation
aws budgets delete-budget \
  --account-id $(aws sts get-caller-identity --query Account --output text) \
  --budget-name "Lab21-Monthly-Budget"
```

## Common Issues & Troubleshooting

### Issue: Email notifications not received
**Solution:**
- Check spam folder
- Confirm SNS subscription from email
- Verify email address in SNS topic subscription

### Issue: Budgets not tracking costs
**Solution:**
- Wait 24 hours for cost allocation tags to activate
- Ensure resources are tagged correctly
- Check budget filters and thresholds

### Issue: CloudWatch billing metrics not appearing
**Solution:**
- Billing metrics only available in us-east-1
- Enable billing alerts in Account settings
- Wait up to 4 hours for first metric publication

### Issue: Cost Explorer showing no data
**Solution:**
- Cost Explorer must be enabled (may take 24 hours)
- Ensure account has actual costs to display
- Check date range selection

## Key Takeaways for SAA-C03 Exam

1. **AWS Budgets:** Proactive cost management with forecasted alerts
2. **Cost Allocation Tags:** Essential for tracking costs by project/team/environment
3. **CloudWatch vs Budgets:** Use both for comprehensive monitoring
4. **Cost Explorer:** Detailed analysis and visualization of historical costs
5. **SNS Integration:** Centralized notification system for alerts
6. **Multi-threshold Alerts:** Different actions for different severity levels
7. **Forecasting:** Prevents cost overruns before they happen
8. **Tag Strategy:** Critical for large organizations with multiple teams/projects

## Best Practices Implemented

- Multiple budget types (account, service, tag-based)
- Graduated alert thresholds (50%, 80%, 100%, 120%)
- Both actual and forecasted cost alerts
- Centralized SNS topics for notifications
- Automated daily/weekly cost reports
- Cost allocation tag strategy
- CloudWatch alarms as backup to budgets
- Lambda-based custom reporting

## Next Steps

- **Lab 22:** Right-size EC2 instances using Compute Optimizer
- **Lab 23:** Optimize S3 storage costs with lifecycle policies
- **Lab 24:** Implement Reserved Instances and Savings Plans
- **Lab 25:** Complete cost optimization in multi-tier application

## Additional Resources

- [AWS Budgets Documentation](https://docs.aws.amazon.com/cost-management/latest/userguide/budgets-managing-costs.html)
- [Cost Explorer User Guide](https://docs.aws.amazon.com/cost-management/latest/userguide/ce-what-is.html)
- [Cost Allocation Tags](https://docs.aws.amazon.com/awsaccountbilling/latest/aboutv2/cost-alloc-tags.html)
- [CloudWatch Billing Alarms](https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/monitor_estimated_charges_with_cloudwatch.html)
- [Cost Optimization Pillar - AWS Well-Architected](https://docs.aws.amazon.com/wellarchitected/latest/cost-optimization-pillar/welcome.html)

## Practice Questions

See `exam-questions/questions.md` for 10 SAA-C03 practice questions related to this lab.
