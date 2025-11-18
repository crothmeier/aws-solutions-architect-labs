# Lab 13: RDS Multi-AZ with Read Replicas

**Difficulty:** Intermediate
**Estimated Time:** 75 minutes
**Cost:** ~$0.30/hour

## Objectives

By completing this lab, you will:

1. Deploy RDS MySQL/PostgreSQL with Multi-AZ for high availability
2. Create Read Replicas for scaling read workloads
3. Demonstrate automatic failover in Multi-AZ deployment
4. Implement automated backups and point-in-time recovery
5. Configure parameter groups and option groups
6. Set up CloudWatch monitoring and alarms
7. Enable encryption at rest and in transit
8. Understand RDS Proxy for connection pooling

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────────┐
│                          VPC (10.0.0.0/16)                          │
│                                                                     │
│  ┌──────────────────────────┐      ┌─────────────────────────────┐ │
│  │   AZ us-east-1a          │      │   AZ us-east-1b             │ │
│  │                          │      │                             │ │
│  │  ┌────────────────────┐  │      │  ┌───────────────────────┐  │ │
│  │  │  Private Subnet    │  │      │  │  Private Subnet       │  │ │
│  │  │  10.0.1.0/24       │  │      │  │  10.0.2.0/24          │  │ │
│  │  │                    │  │      │  │                       │  │ │
│  │  │  ┌──────────────┐  │  │      │  │  ┌─────────────────┐  │  │ │
│  │  │  │ RDS Primary  │◄─┼──┼──────┼──┼─►│ RDS Standby     │  │  │ │
│  │  │  │ (Master)     │  │  │Sync  │  │  │ (Multi-AZ)      │  │  │ │
│  │  │  │ MySQL 8.0    │  │  │Repl  │  │  │ (Automatic      │  │  │ │
│  │  │  │              │  │  │      │  │  │  Failover)      │  │  │ │
│  │  │  │ db.t3.medium │  │  │      │  │  │                 │  │  │ │
│  │  │  └──────┬───────┘  │  │      │  │  └─────────────────┘  │  │ │
│  │  │         │          │  │      │  │                       │  │ │
│  │  │         │ Async    │  │      │  │                       │  │ │
│  │  │         │ Repl     │  │      │  │                       │  │ │
│  │  └─────────┼──────────┘  │      └──┼───────────────────────┘  │ │
│  └────────────┼─────────────┘         │                          │ │
│               │                       │                          │ │
│               ▼                       ▼                          │ │
│  ┌────────────────────────┐  ┌────────────────────────┐          │ │
│  │   AZ us-east-1c        │  │   AZ us-east-1d        │          │ │
│  │  ┌──────────────────┐  │  │  ┌──────────────────┐  │          │ │
│  │  │ Read Replica 1   │  │  │  │ Read Replica 2   │  │          │ │
│  │  │ (Read-only)      │  │  │  │ (Read-only)      │  │          │ │
│  │  │ Can be in        │  │  │  │ Can be cross-    │  │          │ │
│  │  │ different AZ     │  │  │  │ region           │  │          │ │
│  │  └──────────────────┘  │  │  └──────────────────┘  │          │ │
│  └────────────────────────┘  └────────────────────────┘          │ │
│                                                                   │ │
│  ┌─────────────────────────────────────────────────────────────┐ │ │
│  │                   Application Layer                         │ │ │
│  │  ┌───────────────┐  ┌───────────────┐  ┌─────────────────┐ │ │ │
│  │  │ EC2 App       │  │ RDS Proxy     │  │ Lambda          │ │ │ │
│  │  │ Server        │──│ (Connection   │──│ Functions       │ │ │ │
│  │  │               │  │  Pooling)     │  │                 │ │ │ │
│  │  └───────────────┘  └───────────────┘  └─────────────────┘ │ │ │
│  │         │                    │                    │         │ │ │
│  │         └────────────────────┼────────────────────┘         │ │ │
│  │                              │                              │ │ │
│  │                    Write to Primary                         │ │ │
│  │                    Read from Replicas                       │ │ │
│  └─────────────────────────────────────────────────────────────┘ │ │
│                                                                   │ │
│  ┌─────────────────────────────────────────────────────────────┐ │ │
│  │                 CloudWatch Monitoring                        │ │ │
│  │  - CPU Utilization                                          │ │ │
│  │  - Database Connections                                      │ │ │
│  │  - Read/Write IOPS                                          │ │ │
│  │  - Disk Queue Depth                                         │ │ │
│  │  - Replication Lag                                          │ │ │
│  └─────────────────────────────────────────────────────────────┘ │ │
└───────────────────────────────────────────────────────────────────┘
```

## Key Concepts

### RDS Multi-AZ Deployment
- **Purpose:** High availability and automatic failover
- **How it works:**
  - Synchronous replication to standby instance
  - Automatic failover (typically 60-120 seconds)
  - Standby is not accessible for reads
  - Same endpoint DNS (automatic redirection)
- **When failover occurs:**
  - Primary DB instance failure
  - AZ outage
  - DB instance type change
  - OS patching
  - Manual failover

### Read Replicas
- **Purpose:** Scale read workloads, reduce primary load
- **Characteristics:**
  - Asynchronous replication
  - Can have up to 15 read replicas
  - Can be in different regions (cross-region)
  - Can be promoted to standalone DB
  - Separate endpoints for each replica
- **Use cases:**
  - Reporting and analytics
  - Read-heavy workloads
  - Geographic distribution

### Backups and Recovery
1. **Automated Backups:**
   - Daily full backup during backup window
   - Transaction logs backed up every 5 minutes
   - Retention: 0-35 days (default: 7 days)
   - Point-in-time recovery to any second

2. **Manual Snapshots:**
   - User-initiated
   - Retained until manually deleted
   - Can copy across regions

3. **Restore Process:**
   - Creates new RDS instance
   - Cannot restore to existing instance

### Parameter Groups
- Database engine configuration
- Custom vs. default parameter groups
- Dynamic vs. static parameters
- Requires reboot for static parameters

### Encryption
- **At Rest:** AWS KMS encryption
- **In Transit:** SSL/TLS connections
- **Requirements:**
  - Must enable at creation
  - Cannot enable/disable after creation
  - Snapshots are encrypted if source is encrypted

## Prerequisites

- AWS Account
- VPC with private subnets in multiple AZs
- AWS CLI configured
- Basic SQL knowledge

## Deployment Options

### Option 1: CloudFormation (Recommended)

```bash
cd lab-13-rds-multiaz

# Deploy using CloudFormation
aws cloudformation create-stack \
  --stack-name lab13-rds-multiaz \
  --template-body file://cloudformation/template.yaml \
  --parameters \
    ParameterKey=EnvironmentName,ParameterValue=Lab13 \
    ParameterKey=DBPassword,ParameterValue=YourSecurePassword123! \
  --capabilities CAPABILITY_IAM \
  --region us-east-1

# Wait for completion (15-20 minutes)
aws cloudformation wait stack-create-complete \
  --stack-name lab13-rds-multiaz \
  --region us-east-1

# Get outputs
aws cloudformation describe-stacks \
  --stack-name lab13-rds-multiaz \
  --query 'Stacks[0].Outputs' \
  --region us-east-1
```

### Option 2: Terraform

```bash
cd lab-13-rds-multiaz/terraform

terraform init
terraform plan
terraform apply -auto-approve

# View outputs
terraform output
```

### Option 3: Automated Script

```bash
cd lab-13-rds-multiaz
./scripts/deploy.sh
```

## Testing & Validation

```bash
# Run validation tests
./scripts/test.sh

# Expected validations:
# ✓ RDS instance created with Multi-AZ
# ✓ Read replicas created
# ✓ Security groups configured
# ✓ Parameter group applied
# ✓ Automated backups enabled
# ✓ Encryption enabled
# ✓ Database connection successful
# ✓ Read/write operations work
```

## Manual Verification Steps

### 1. Connect to Primary Database

```bash
# Get RDS endpoint
RDS_ENDPOINT=$(aws cloudformation describe-stacks \
  --stack-name lab13-rds-multiaz \
  --query 'Stacks[0].Outputs[?OutputKey==`DBEndpoint`].OutputValue' \
  --output text)

# Connect using MySQL client
mysql -h $RDS_ENDPOINT -u admin -p

# Or PostgreSQL
psql -h $RDS_ENDPOINT -U admin -d mydb
```

### 2. Test Read Replica

```bash
# Get read replica endpoint
REPLICA_ENDPOINT=$(aws cloudformation describe-stacks \
  --stack-name lab13-rds-multiaz \
  --query 'Stacks[0].Outputs[?OutputKey==`ReadReplicaEndpoint`].OutputValue' \
  --output text)

# Connect to read replica
mysql -h $REPLICA_ENDPOINT -u admin -p

# Try write operation (should fail)
mysql> CREATE TABLE test (id INT);
# Error: read-only instance

# Read operations work
mysql> SELECT * FROM information_schema.tables;
```

### 3. Test Automatic Failover

```bash
# Trigger failover (using AWS CLI)
aws rds reboot-db-instance \
  --db-instance-identifier lab13-primary-db \
  --force-failover \
  --region us-east-1

# Monitor failover process
aws rds describe-db-instances \
  --db-instance-identifier lab13-primary-db \
  --query 'DBInstances[0].DBInstanceStatus' \
  --region us-east-1

# Connection should automatically reconnect (60-120 seconds)
# DNS endpoint remains the same
```

### 4. Create Manual Snapshot

```bash
# Create snapshot
aws rds create-db-snapshot \
  --db-instance-identifier lab13-primary-db \
  --db-snapshot-identifier lab13-manual-snapshot-$(date +%Y%m%d) \
  --region us-east-1

# List snapshots
aws rds describe-db-snapshots \
  --db-instance-identifier lab13-primary-db \
  --region us-east-1
```

### 5. Monitor with CloudWatch

```bash
# Get CPU utilization
aws cloudwatch get-metric-statistics \
  --namespace AWS/RDS \
  --metric-name CPUUtilization \
  --dimensions Name=DBInstanceIdentifier,Value=lab13-primary-db \
  --start-time $(date -u -d '1 hour ago' +%Y-%m-%dT%H:%M:%S) \
  --end-time $(date -u +%Y-%m-%dT%H:%M:%S) \
  --period 300 \
  --statistics Average \
  --region us-east-1

# Get database connections
aws cloudwatch get-metric-statistics \
  --namespace AWS/RDS \
  --metric-name DatabaseConnections \
  --dimensions Name=DBInstanceIdentifier,Value=lab13-primary-db \
  --start-time $(date -u -d '1 hour ago' +%Y-%m-%dT%H:%M:%S) \
  --end-time $(date -u +%Y-%m-%dT%H:%M:%S) \
  --period 300 \
  --statistics Average \
  --region us-east-1
```

## Cost Estimation

```bash
# Run cost calculator
python3 cost-calculator/estimate.py

# Expected monthly cost:
# RDS MySQL db.t3.medium Multi-AZ:
# - Primary + Standby: ~$120/month
# - 2 Read Replicas (db.t3.small): ~$60/month
#
# Storage (100 GB GP3):
# - Multi-AZ: $23/month × 2 = $46/month
# - Read Replicas: $23/month × 2 = $46/month
#
# Backup Storage (100 GB):
# - First 100 GB free
# - Additional: $0.095/GB
#
# Total: ~$270/month (Multi-AZ + 2 Replicas)
# Lab minimal usage: ~$5-10 for few hours
```

## Cleanup

```bash
# Option 1: Automated cleanup
./scripts/cleanup.sh

# Option 2: CloudFormation
aws cloudformation delete-stack --stack-name lab13-rds-multiaz --region us-east-1

# Option 3: Terraform
cd terraform
terraform destroy -auto-approve
```

## Common Issues & Troubleshooting

### Issue: Cannot connect to RDS
**Solution:**
- Check security group allows your IP
- Verify database is in "Available" state
- Confirm you're in VPC or using VPN/bastion

### Issue: Failover taking too long
**Solution:**
- Network issues may delay failover
- Large transactions being committed
- Expected: 60-120 seconds

### Issue: Read replica lag is high
**Solution:**
- Check primary load (may be overwhelmed)
- Upgrade replica instance size
- Check network between AZs/regions

### Issue: Backup window conflicts with peak hours
**Solution:**
- Modify backup window to off-peak hours
- Use Multi-AZ (backups taken from standby)

## Key Takeaways for SAA-C03 Exam

1. **Multi-AZ:** Synchronous replication, automatic failover, high availability
2. **Read Replicas:** Asynchronous replication, scalability, up to 15 replicas
3. **Multi-AZ vs Read Replicas:** Multi-AZ for HA, Read Replicas for performance
4. **Failover:** 60-120 seconds, automatic, same endpoint
5. **Backups:** Automated (0-35 days) + manual snapshots
6. **Point-in-Time Recovery:** To any second within retention period
7. **Encryption:** Must enable at creation, KMS keys
8. **Cross-Region Read Replicas:** Disaster recovery, low-latency reads
9. **Promote Replica:** Can become standalone database
10. **Parameter Groups:** Database configuration, static vs dynamic
11. **RDS Proxy:** Connection pooling for serverless and Lambda
12. **Maintenance Windows:** OS patches, engine upgrades

## Real-World Use Cases

1. **E-commerce:** Multi-AZ for order processing, read replicas for product catalog
2. **Analytics:** Read replicas for reporting without impacting production
3. **Global Apps:** Cross-region replicas for low-latency access
4. **Compliance:** Automated backups with 35-day retention
5. **Disaster Recovery:** Cross-region replicas and snapshots

## Next Steps

- **Lab 14:** DynamoDB Global Tables for NoSQL database replication
- **Lab 15:** Compare RDS with other storage options
- **Advanced:** Aurora for better performance and features

## Additional Resources

- [RDS Multi-AZ](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/Concepts.MultiAZ.html)
- [RDS Read Replicas](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/USER_ReadRepl.html)
- [RDS Backups](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/USER_WorkingWithAutomatedBackups.html)
- [RDS Proxy](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/rds-proxy.html)

## Practice Questions

See `exam-questions/questions.md` for 10 SAA-C03 practice questions related to this lab.
