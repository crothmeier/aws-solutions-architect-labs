# Lab 12: S3 Cross-Region Replication and Transfer Acceleration

**Difficulty:** Intermediate
**Estimated Time:** 60 minutes
**Cost:** ~$0.20/hour

## Objectives

By completing this lab, you will:

1. Configure S3 Cross-Region Replication (CRR) between buckets
2. Set up S3 Same-Region Replication (SRR) for compliance
3. Enable S3 Transfer Acceleration for faster uploads
4. Implement replication rules with filtering (prefix, tags)
5. Understand S3 Replication Time Control (RTC)
6. Use S3 Select for efficient data retrieval
7. Configure S3 Batch Replication for existing objects
8. Integrate with S3 Glacier for archival

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────────┐
│                          Multi-Region Setup                         │
│                                                                     │
│  ┌──────────────────────────┐          ┌─────────────────────────┐ │
│  │   us-east-1 (Primary)    │          │   us-west-2 (DR)        │ │
│  │                          │          │                         │ │
│  │  ┌────────────────────┐  │  CRR     │  ┌───────────────────┐  │ │
│  │  │  Source Bucket     │──┼─────────►│  │ Replica Bucket    │  │ │
│  │  │  (Versioned)       │  │          │  │ (Versioned)       │  │ │
│  │  │                    │  │          │  │                   │  │ │
│  │  │ - Documents/       │  │ Replicate│  │ - Documents/      │  │ │
│  │  │ - Images/          │  │ All      │  │ - Images/         │  │ │
│  │  │ - Videos/          │  │          │  │ - Videos/         │  │ │
│  │  │                    │  │          │  │                   │  │ │
│  │  │ SSE-KMS Encrypted  │  │          │  │ SSE-KMS Encrypted │  │ │
│  │  └────────────────────┘  │          │  └───────────────────┘  │ │
│  │           │               │          │           │             │ │
│  │           │ SRR          │          │           │             │ │
│  │           ▼               │          │           ▼             │ │
│  │  ┌────────────────────┐  │          │  ┌───────────────────┐  │ │
│  │  │  Compliance Copy   │  │          │  │  Glacier Archive  │  │ │
│  │  │  (Same Region)     │  │          │  │  (Auto-archive)   │  │ │
│  │  └────────────────────┘  │          │  └───────────────────┘  │ │
│  └──────────────────────────┘          └─────────────────────────┘ │
│                                                                     │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │              S3 Transfer Acceleration                       │   │
│  │                                                              │   │
│  │   Internet → CloudFront Edge → AWS Network → S3 Bucket     │   │
│  │   (Public)    (300+ Locations)   (Optimized)   (Faster)    │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │                  IAM Replication Role                        │   │
│  │  - Permissions to read from source                          │   │
│  │  - Permissions to write to destination                      │   │
│  │  - KMS permissions for encryption                           │   │
│  └─────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

## Key Concepts

### S3 Cross-Region Replication (CRR)
- **Purpose:** Disaster recovery, compliance, lower latency access
- **Requirements:** Versioning enabled on both buckets
- **Features:** Automatic, asynchronous replication
- **Use Cases:**
  - Disaster recovery and business continuity
  - Minimize latency for global users
  - Maintain copies in different AWS accounts

### S3 Same-Region Replication (SRR)
- **Purpose:** Compliance, log aggregation, live replication
- **Benefits:** Lower cost than CRR, same compliance benefits
- **Use Cases:**
  - Aggregate logs from multiple buckets
  - Replicate between production and test accounts
  - Maintain compliance copies with different encryption

### S3 Transfer Acceleration
- **Technology:** Uses CloudFront edge locations
- **Speed Improvement:** Up to 500% faster for long distances
- **Cost:** $0.04-$0.08 per GB transferred
- **Use Cases:** Large file uploads from distant locations

### S3 Replication Time Control (RTC)
- **SLA:** 99.99% of objects replicated within 15 minutes
- **Cost:** Additional charge per GB
- **Monitoring:** CloudWatch metrics and S3 Replication metrics

### S3 Select
- **Purpose:** Retrieve subset of data using SQL
- **Benefits:** Reduce data transfer costs, faster queries
- **Supported Formats:** CSV, JSON, Parquet
- **Use Case:** Query large log files without downloading

## Prerequisites

- AWS Account
- AWS CLI configured
- Permissions for S3, IAM, and KMS in multiple regions
- Basic understanding of S3 concepts

## Deployment Options

### Option 1: CloudFormation (Recommended)

```bash
cd lab-12-s3-replication

# Deploy using CloudFormation
aws cloudformation create-stack \
  --stack-name lab12-s3-replication \
  --template-body file://cloudformation/template.yaml \
  --parameters ParameterKey=EnvironmentName,ParameterValue=Lab12 \
  --capabilities CAPABILITY_NAMED_IAM \
  --region us-east-1

# Wait for completion
aws cloudformation wait stack-create-complete \
  --stack-name lab12-s3-replication \
  --region us-east-1

# Get outputs
aws cloudformation describe-stacks \
  --stack-name lab12-s3-replication \
  --query 'Stacks[0].Outputs' \
  --region us-east-1
```

### Option 2: Terraform

```bash
cd lab-12-s3-replication/terraform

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
cd lab-12-s3-replication
./scripts/deploy.sh
```

## Testing & Validation

```bash
# Run validation tests
./scripts/test.sh

# Expected validations:
# ✓ Source and destination buckets created
# ✓ Versioning enabled on both buckets
# ✓ Replication rule configured
# ✓ IAM role has correct permissions
# ✓ Transfer Acceleration enabled
# ✓ Object replication works
# ✓ S3 Select queries work
# ✓ Replication metrics available
```

## Manual Verification Steps

### 1. Test Cross-Region Replication

```bash
# Get bucket names
SOURCE_BUCKET=$(aws cloudformation describe-stacks \
  --stack-name lab12-s3-replication \
  --region us-east-1 \
  --query 'Stacks[0].Outputs[?OutputKey==`SourceBucketName`].OutputValue' \
  --output text)

DEST_BUCKET=$(aws cloudformation describe-stacks \
  --stack-name lab12-s3-replication \
  --region us-east-1 \
  --query 'Stacks[0].Outputs[?OutputKey==`DestinationBucketName`].OutputValue' \
  --output text)

# Upload a file to source bucket
echo "Test replication content" > test-replication.txt
aws s3 cp test-replication.txt s3://$SOURCE_BUCKET/documents/test-replication.txt \
  --region us-east-1

# Wait 1-2 minutes for replication
sleep 120

# Check if file exists in destination (us-west-2)
aws s3 ls s3://$DEST_BUCKET/documents/ --region us-west-2

# Download from destination to verify
aws s3 cp s3://$DEST_BUCKET/documents/test-replication.txt \
  replicated-file.txt \
  --region us-west-2

cat replicated-file.txt  # Should match original
```

### 2. Test Transfer Acceleration

```bash
# Compare speeds with and without acceleration
# Note: Requires large file for noticeable difference

# Get Transfer Acceleration endpoint
ACCEL_ENDPOINT=$(aws cloudformation describe-stacks \
  --stack-name lab12-s3-replication \
  --region us-east-1 \
  --query 'Stacks[0].Outputs[?OutputKey==`TransferAccelerationEndpoint`].OutputValue' \
  --output text)

# Create a test file (10MB)
dd if=/dev/urandom of=large-file.bin bs=1M count=10

# Upload using standard endpoint (measure time)
time aws s3 cp large-file.bin s3://$SOURCE_BUCKET/standard-upload.bin \
  --region us-east-1

# Upload using acceleration endpoint (measure time)
time aws s3 cp large-file.bin s3://$SOURCE_BUCKET/accelerated-upload.bin \
  --endpoint-url https://$ACCEL_ENDPOINT \
  --region us-east-1

# Compare times (acceleration is faster for distant regions)
```

### 3. Test S3 Select

```bash
# Create a CSV file
cat > data.csv << 'EOF'
Name,Age,City,Country
John,30,Seattle,USA
Jane,25,London,UK
Bob,35,Sydney,Australia
Alice,28,Tokyo,Japan
EOF

# Upload to S3
aws s3 cp data.csv s3://$SOURCE_BUCKET/data/data.csv --region us-east-1

# Query using S3 Select
aws s3api select-object-content \
  --bucket $SOURCE_BUCKET \
  --key data/data.csv \
  --expression "SELECT * FROM S3Object WHERE Age > 28" \
  --expression-type SQL \
  --input-serialization '{"CSV": {"FileHeaderInfo": "USE", "RecordDelimiter": "\n", "FieldDelimiter": ","}}' \
  --output-serialization '{"CSV": {}}' \
  --region us-east-1 \
  result.csv

cat result.csv  # Shows only filtered results
```

### 4. Verify Replication Configuration

```bash
# Check replication configuration
aws s3api get-bucket-replication \
  --bucket $SOURCE_BUCKET \
  --region us-east-1

# Check replication status of an object
aws s3api head-object \
  --bucket $SOURCE_BUCKET \
  --key documents/test-replication.txt \
  --region us-east-1 \
  --query 'ReplicationStatus'

# Expected: COMPLETED or PENDING
```

### 5. Monitor Replication Metrics

```bash
# Get replication metrics (CloudWatch)
aws cloudwatch get-metric-statistics \
  --namespace AWS/S3 \
  --metric-name ReplicationLatency \
  --dimensions Name=SourceBucket,Value=$SOURCE_BUCKET \
  --start-time $(date -u -d '1 hour ago' +%Y-%m-%dT%H:%M:%S) \
  --end-time $(date -u +%Y-%m-%dT%H:%M:%S) \
  --period 3600 \
  --statistics Average \
  --region us-east-1
```

## Cost Estimation

```bash
# Run cost calculator
python3 cost-calculator/estimate.py

# Expected monthly cost breakdown:
# Storage (100 GB in each region):
# - Source bucket (us-east-1): ~$2.30/month
# - Destination bucket (us-west-2): ~$2.30/month
#
# Replication Costs:
# - Data transfer (CRR): $0.02/GB = $2.00 for 100 GB
# - Replication requests: ~$0.50/month
#
# Transfer Acceleration (100 GB upload):
# - Acceleration fee: $4.00-$8.00/month
# - Standard transfer: Free (upload)
#
# S3 Select (1,000 queries on 1 GB):
# - Scanned data: $0.002/GB scanned = $0.002
# - Returned data: $0.0007/GB returned
#
# Total: ~$10-15/month (moderate usage)
# Lab usage: <$1/month
```

## Cleanup

```bash
# Option 1: Automated cleanup
./scripts/cleanup.sh

# Option 2: Manual CloudFormation cleanup
# First, empty all buckets in both regions
for bucket in $SOURCE_BUCKET $DEST_BUCKET; do
  region=$(aws s3api get-bucket-location --bucket $bucket --query 'LocationConstraint' --output text)
  [ "$region" == "None" ] && region="us-east-1"

  aws s3 rm s3://$bucket --recursive --region $region

  # Delete versions
  aws s3api list-object-versions --bucket $bucket --region $region --output json | \
  jq -r '.Versions[] | .Key + " " + .VersionId' | \
  while read key versionId; do
    aws s3api delete-object --bucket $bucket --key "$key" --version-id "$versionId" --region $region
  done
done

# Delete stack
aws cloudformation delete-stack --stack-name lab12-s3-replication --region us-east-1

# Option 3: Terraform
cd terraform
terraform destroy -auto-approve
```

## Common Issues & Troubleshooting

### Issue: Replication not working
**Solution:**
- Verify versioning enabled on both buckets
- Check IAM role permissions
- Ensure destination bucket is in different region (for CRR)
- Check replication rule filters (prefix, tags)

### Issue: Transfer Acceleration not faster
**Solution:**
- Transfer Acceleration benefits long-distance transfers
- Test from a location far from bucket region
- Use files >10MB for noticeable improvement

### Issue: S3 Select returns error
**Solution:**
- Verify file format (CSV, JSON, Parquet)
- Check SQL syntax
- Ensure proper input serialization format

### Issue: Replication failing for encrypted objects
**Solution:**
- Grant KMS decrypt permission on source key
- Grant KMS encrypt permission on destination key
- Update IAM replication role policy

## Key Takeaways for SAA-C03 Exam

1. **Replication Requirements:** Both buckets must have versioning enabled
2. **CRR vs SRR:** CRR for DR/compliance across regions, SRR for same-region copies
3. **Replication Scope:** Only new objects replicate by default (use Batch Replication for existing)
4. **Delete Markers:** Not replicated by default (must enable in rule)
5. **Transfer Acceleration:** Uses CloudFront edge locations, costs extra
6. **Replication Time Control:** 99.99% within 15 minutes, additional cost
7. **S3 Select:** Query data in place, reduces transfer costs
8. **Encryption:** Can replicate encrypted objects with proper KMS permissions
9. **Lifecycle Policies:** Can differ between source and destination
10. **Metrics:** Monitor replication with CloudWatch metrics

## Real-World Use Cases

1. **Disaster Recovery:** Replicate critical data to another region
2. **Global Applications:** Low-latency access from multiple regions
3. **Compliance:** Maintain copies in specific regions for regulatory requirements
4. **Data Lakes:** Replicate data for analytics in multiple regions
5. **Backup Strategy:** Automated cross-region backups
6. **Development/Test:** SRR to maintain test environment copies

## Next Steps

- **Lab 11:** Review S3 Lifecycle policies for cost optimization
- **Lab 15:** Compare S3 with EFS and EBS
- **Lab 17:** Use S3 events with Lambda for automated workflows

## Additional Resources

- [S3 Replication](https://docs.aws.amazon.com/AmazonS3/latest/userguide/replication.html)
- [S3 Transfer Acceleration](https://docs.aws.amazon.com/AmazonS3/latest/userguide/transfer-acceleration.html)
- [S3 Select](https://docs.aws.amazon.com/AmazonS3/latest/userguide/selecting-content-from-objects.html)
- [Replication Time Control](https://aws.amazon.com/s3/features/replication-time-control/)

## Practice Questions

See `exam-questions/questions.md` for 10 SAA-C03 practice questions related to this lab.
