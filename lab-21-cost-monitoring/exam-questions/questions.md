# Lab 21: Practice Exam Questions

## SAA-C03 Practice Questions - Cost Monitoring and Optimization

### Question 1
A company wants to receive notifications when their monthly AWS bill is forecasted to exceed $10,000. They need alerts at 80% and 100% of the budget. Which AWS service should they use?

A. CloudWatch Billing Alarms only
B. AWS Cost Explorer with manual monitoring
C. AWS Budgets with forecasted notifications
D. AWS Cost Anomaly Detection

**Answer: C**

**Explanation:**
AWS Budgets is the correct choice because it supports:
- Setting custom budget thresholds ($10,000 in this case)
- **Forecasted notifications** - alerts when spending is predicted to exceed budget
- Multiple threshold alerts (80%, 100%)
- Both actual and forecasted cost tracking

Option A: CloudWatch Billing Alarms only track actual spending, not forecasted
Option B: Cost Explorer provides visibility but no automated alerting
Option D: Cost Anomaly Detection finds unusual spending patterns, not threshold-based budgets

**Domain:** Cost-Optimized Architectures (20%)

---

### Question 2
An organization with multiple teams wants to track AWS costs by department. Each team tags their resources with a "Department" tag. What steps are required to view costs by department in Cost Explorer? (Choose TWO)

A. Enable Cost Explorer in the AWS Cost Management console
B. Activate the "Department" cost allocation tag in the Billing console
C. Create a CloudWatch dashboard for department costs
D. Wait 24 hours after tag activation for data to appear
E. Create an AWS Budget for each department

**Answer: B, D**

**Explanation:**
To track costs by custom tags in Cost Explorer:
1. **Tag resources** with user-defined tags (already done - "Department")
2. **Activate cost allocation tags** in Billing console (Option B)
3. **Wait 24 hours** for tags to appear in Cost Explorer (Option D)

Option A: Cost Explorer may need to be enabled, but this is one-time setup
Option C: CloudWatch dashboards don't natively show cost allocation by tags
Option E: Budgets are optional, not required for Cost Explorer viewing

**Important:** Cost allocation tags take up to 24 hours to activate and appear in reports.

**Domain:** Cost-Optimized Architectures (20%)

---

### Question 3
A Solutions Architect needs to monitor estimated AWS charges and send notifications when spending exceeds $500. The solution must use native AWS services and provide alerts within 4-6 hours of threshold breach. What is the MOST appropriate solution?

A. AWS Budgets with actual cost alerts
B. CloudWatch Billing Alarm with SNS notification
C. Cost Explorer with daily email reports
D. AWS Cost Anomaly Detection

**Answer: B**

**Explanation:**
CloudWatch Billing Alarms are ideal for this scenario because:
- Monitor **EstimatedCharges** metric in CloudWatch
- Billing metrics update every **4 hours** (meets the 4-6 hour requirement)
- Integrate with **SNS** for immediate notifications
- Available in **us-east-1 region** for billing metrics
- Simple threshold-based alerting

Option A: AWS Budgets update less frequently (can take up to 3 times per day)
Option C: Cost Explorer doesn't provide real-time alerting
Option D: Anomaly Detection is for unusual patterns, not threshold-based alerts

**Note:** CloudWatch billing alarms only work in us-east-1 region but monitor global costs.

**Domain:** Cost-Optimized Architectures (20%)

---

### Question 4
A company has created several AWS Budgets but is not receiving email notifications despite exceeding budget thresholds. What are the possible causes? (Choose TWO)

A. The SNS topic subscription email was not confirmed
B. Budgets don't support email notifications; only SMS is supported
C. The budget notification threshold is set to "forecasted" but only "actual" spending is monitored
D. Cost allocation tags are not activated
E. The budget is configured for the wrong account ID

**Answer: A, E**

**Explanation:**
Common issues with AWS Budget notifications:

Option A (Correct): SNS email subscriptions require **confirmation**. Check spam folder for confirmation email.

Option E (Correct): Budgets are account-specific. If created for wrong account ID, notifications won't trigger.

Option B (Incorrect): Budgets support email, SNS, and Chatbot notifications

Option C (Incorrect): This is a valid configuration - forecasted vs actual are different notification types

Option D (Incorrect): Tags aren't required for budgets unless using tag-based filters

**Troubleshooting steps:**
1. Verify SNS subscription is "Confirmed" (not "PendingConfirmation")
2. Check account ID matches the AWS account being monitored
3. Verify budget threshold and notification settings

**Domain:** Cost-Optimized Architectures (20%)

---

### Question 5
A financial services company needs to analyze AWS costs for the past 12 months, grouped by service and filtered by a specific cost center tag. They want to create custom reports and save them for recurring use. Which AWS service provides this capability?

A. AWS Budgets
B. AWS Cost Explorer
C. CloudWatch Metrics
D. AWS Cost and Usage Report (CUR)

**Answer: B**

**Explanation:**
AWS Cost Explorer is the correct choice because it provides:
- **Historical cost analysis** (up to 12 months)
- **Filtering** by tags (cost center tag)
- **Grouping** by multiple dimensions (service, account, region, tag, etc.)
- **Saved reports** for recurring analysis
- **Visualization** with graphs and charts
- **Forecasting** future costs

Option A: Budgets are for threshold-based alerting, not analysis
Option C: CloudWatch Metrics track performance, not detailed cost breakdown
Option D: CUR provides raw data but requires setup with S3 and Athena for analysis

**Use Case Comparison:**
- Cost Explorer: Interactive analysis with UI
- CUR: Detailed programmatic access to cost data
- Budgets: Proactive cost management with alerts

**Domain:** Cost-Optimized Architectures (20%)

---

### Question 6
An enterprise wants to programmatically retrieve AWS cost data daily and integrate it into their internal reporting system. Which combination of services should they use? (Choose TWO)

A. AWS Cost Explorer API
B. AWS Budgets API
C. Lambda function scheduled with EventBridge
D. CloudWatch Logs Insights
E. AWS Systems Manager Parameter Store

**Answer: A, C**

**Explanation:**
Best practice for programmatic cost data retrieval:

Option A (Correct): **Cost Explorer API** provides programmatic access to cost data
- `GetCostAndUsage` - retrieve historical costs
- `GetCostForecast` - get cost forecasts
- Filter by service, tag, time period
- First 100 requests/month are free

Option C (Correct): **Lambda + EventBridge** for automation
- EventBridge schedules daily execution
- Lambda calls Cost Explorer API
- Lambda processes and sends data to internal systems
- Serverless, cost-effective solution

Option B: Budgets API manages budgets, doesn't retrieve detailed cost data
Option D: CloudWatch Logs Insights queries logs, not cost data
Option E: Parameter Store is for configuration management

**Implementation Pattern:**
```
EventBridge Rule (cron) → Lambda → Cost Explorer API → Internal System
```

**Domain:** Cost-Optimized Architectures (20%)

---

### Question 7
A company has three AWS accounts and wants to implement consolidated billing. They also need to set budgets and track costs separately for each account. What should they do?

A. Create AWS Budgets in the management account only
B. Enable Cost Explorer in each member account separately
C. Use AWS Organizations with consolidated billing; create budgets in management account with account-level filters
D. Create separate billing alarms in each account using CloudWatch

**Answer: C**

**Explanation:**
AWS Organizations with consolidated billing provides:
- **Single payer account** (management account)
- **Cost aggregation** across all accounts
- **Member account visibility** to their own costs
- **Management account** can view all costs

For budgets in consolidated billing:
- Create budgets in **management account**
- Use **account-level filters** to track specific accounts
- Can also create **organization-wide budgets**
- Member accounts can create their own budgets

Option A: Partially correct but missing consolidated billing setup
Option B: Cost Explorer is enabled at organization level
Option D: Possible but not centralized; misses consolidated billing benefits

**Best Practice:**
- Management account: Overall budgets and cross-account visibility
- Member accounts: Optional account-specific budgets
- Use cost allocation tags for granular tracking

**Domain:** Cost-Optimized Architectures (20%)

---

### Question 8
A Solutions Architect configured a CloudWatch billing alarm in the eu-west-1 region but it's not receiving any metric data. What is the issue?

A. Billing alarms require IAM permissions that are missing
B. CloudWatch billing metrics are only available in the us-east-1 region
C. Cost Explorer must be enabled before billing metrics appear
D. Billing data takes 24 hours to populate

**Answer: B**

**Explanation:**
CloudWatch billing metrics have a specific regional requirement:
- **Only available in us-east-1 region**
- However, they monitor **global AWS charges** across all regions
- Billing alarms **must be created in us-east-1**
- Billing metrics are published approximately every **4 hours**

**Common mistake:** Creating billing alarms in other regions where they won't receive data.

**Correct implementation:**
1. Switch to us-east-1 region
2. Enable billing alerts in Account Preferences (if not already enabled)
3. Create CloudWatch alarm on EstimatedCharges metric
4. Alarm monitors total account charges globally

Option A: IAM permissions needed but not the primary issue
Option C: Cost Explorer is independent of CloudWatch billing metrics
Option D: Initial setup may take time, but region is the key issue here

**Domain:** Cost-Optimized Architectures (20%)

---

### Question 9
A development team wants to receive weekly cost summaries showing the top 10 AWS services by spend, with 7-day forecasts. The solution should be automated and cost-effective. What is the BEST implementation?

A. Manually check Cost Explorer dashboard every week
B. Use AWS Cost Anomaly Detection with weekly reports
C. Create a Lambda function that calls Cost Explorer API, scheduled weekly with EventBridge, sending results via SNS
D. Subscribe to AWS Cost and Usage Report with Athena queries

**Answer: C**

**Explanation:**
This solution is optimal because:

**Lambda + Cost Explorer API + EventBridge + SNS:**
- **Lambda** is serverless and cost-effective (likely free tier)
- **Cost Explorer API** provides programmatic access to cost data
  - `GetCostAndUsage` for historical data
  - `GetCostForecast` for predictions
  - Group by SERVICE dimension
- **EventBridge** schedules weekly execution (free)
- **SNS** sends formatted email reports (email delivery is free)

**Cost considerations:**
- Lambda: Free tier covers 1M requests
- Cost Explorer API: First 100 requests/month free
- EventBridge: Standard rules are free
- SNS: Email notifications are free
- Total cost: ~$0/month within free tier

Option A: Not automated
Option B: Anomaly Detection finds unusual patterns, not regular reports
Option D: CUR + Athena works but more complex and potentially costlier

**This is exactly what Lab 21 implements!**

**Domain:** Cost-Optimized Architectures (20%)

---

### Question 10
A company wants to track costs for resources across multiple projects. Each resource is tagged with "Project:ProjectName". They need to create separate budgets for each project and receive alerts at 90% of the budget threshold. What is the correct approach?

A. Create one AWS Budget with multiple notification thresholds
B. Create separate budgets for each project, using cost filters on the Project tag
C. Use CloudWatch billing alarms with tag-based filters
D. Create custom Cost Explorer reports for each project

**Answer: B**

**Explanation:**
Correct implementation for project-based budgeting:

1. **Activate cost allocation tag** "Project" in Billing console
2. **Create separate budgets** for each project:
   - Budget Type: Cost
   - Filters: Add tag filter `Project = ProjectName`
   - Set budget amount
   - Configure notification at 90% threshold
3. **Wait 24 hours** for tag data to populate

Option A: One budget can't track multiple projects separately
Option C: CloudWatch billing alarms don't support tag-based filtering
Option D: Cost Explorer provides visibility but not automated alerts

**Budget Configuration Example:**
```
Budget Name: Project-WebApp-Budget
Filter: Tag:Project = WebApp
Amount: $1,000
Notifications:
  - 90% (Actual) → email
  - 90% (Forecasted) → email
```

**Benefits:**
- Independent tracking per project
- Forecasted alerts prevent overruns
- Tag-based attribution for chargeback/showback

**Domain:** Cost-Optimized Architectures (20%)

---

## Score Interpretation

- **9-10 correct:** Excellent understanding of AWS cost monitoring
- **7-8 correct:** Good grasp, review missed concepts
- **5-6 correct:** Adequate, but needs more practice
- **Below 5:** Review Lab 21 materials and AWS cost management documentation

## Key Topics Covered

1. AWS Budgets vs CloudWatch Billing Alarms
2. Cost allocation tags and activation process
3. Cost Explorer API and programmatic access
4. Regional requirements for billing metrics (us-east-1)
5. SNS integration for notifications
6. Forecasted vs actual cost alerts
7. Consolidated billing with AWS Organizations
8. Lambda-based cost reporting automation
9. Tag-based cost tracking and filtering
10. Budget configuration and troubleshooting

## Next Steps

- Complete Lab 22 to learn about right-sizing EC2 instances
- Complete Lab 23 for S3 storage optimization
- Complete Lab 24 for Reserved Instances and Savings Plans
- Review [AWS Cost Management Documentation](https://docs.aws.amazon.com/cost-management/)
- Practice hands-on budget creation and Cost Explorer analysis
