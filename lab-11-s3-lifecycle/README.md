# Lab 11: S3 Bucket Policies, Versioning, and Lifecycle Management

**Difficulty:** Intermediate
**Estimated Time:** 60 minutes
**Cost:** ~$0.10/hour

## Objectives

By completing this lab, you will:

1. Create S3 buckets with versioning enabled
2. Implement bucket policies and IAM policies for access control
3. Configure lifecycle rules for automatic storage class transitions
4. Understand S3 encryption options (SSE-S3, SSE-KMS, SSE-C)
5. Implement MFA Delete for additional security
6. Use S3 Object Lock for compliance
7. Understand cost optimization through storage classes

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────────┐
│                          AWS Account                                │
│                                                                     │
│  ┌───────────────────────────────────────────────────────────────┐ │
│  │                  S3 Bucket (Versioned)                        │ │
│  │                                                               │ │
│  │  ┌──────────────────────────────────────────────────────┐   │ │
│  │  │  Current Objects (Standard Storage)                   │   │ │
│  │  │  - object-v3.txt (Latest)                            │   │ │
│  │  │  - document-v2.pdf (Latest)                          │   │ │
│  │  └──────────────────────────────────────────────────────┘   │ │
│  │                                                               │ │
│  │  ┌──────────────────────────────────────────────────────┐   │ │
│  │  │  Previous Versions                                    │   │ │
│  │  │                                                       │   │ │
│  │  │  30 days → Standard-IA                               │   │ │
│  │  │  - object-v2.txt                                     │   │ │
│  │  │  - object-v1.txt                                     │   │ │
│  │  │                                                       │   │ │
│  │  │  90 days → Glacier Instant Retrieval                 │   │ │
│  │  │  - document-v1.pdf                                   │   │ │
│  │  │                                                       │   │ │
│  │  │  180 days → Glacier Flexible Retrieval               │   │ │
│  │  │  365 days → Glacier Deep Archive                     │   │ │
│  │  │  730 days → Delete                                    │   │ │
│  │  └──────────────────────────────────────────────────────┘   │ │
│  │                                                               │ │
│  │  Encryption: SSE-KMS                                          │ │
│  │  Bucket Policy: Enforce HTTPS, Deny unencrypted uploads      │ │
│  │  MFA Delete: Enabled                                          │ │
│  │  Object Lock: Governance mode                                 │ │
│  └───────────────────────────────────────────────────────────────┘ │
│                                                                     │
│  ┌───────────────────────────────────────────────────────────────┐ │
│  │                    IAM Policies                               │ │
│  │  - ReadOnly Policy (s3:GetObject)                            │ │
│  │  - ReadWrite Policy (s3:GetObject, s3:PutObject)             │ │
│  │  - Admin Policy (Full control)                               │ │
│  └───────────────────────────────────────────────────────────────┘ │
│                                                                     │
│  ┌───────────────────────────────────────────────────────────────┐ │
│  │                    KMS Key                                    │ │
│  │  - For SSE-KMS encryption                                     │ │
│  │  - Automatic key rotation enabled                             │ │
│  └───────────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────────┘
```

## Key Concepts

### S3 Versioning
- Protects against accidental deletion and overwrites
- Every object modification creates a new version
- Can recover deleted objects (delete markers)
- Integrates with lifecycle policies

### S3 Storage Classes
1. **Standard:** Frequent access, low latency (default)
2. **Standard-IA:** Infrequent access, lower cost
3. **One Zone-IA:** Single AZ, even lower cost
4. **Glacier Instant Retrieval:** Long-term, millisecond retrieval
5. **Glacier Flexible Retrieval:** Long-term, minutes-hours retrieval
6. **Glacier Deep Archive:** Lowest cost, 12-hour retrieval
7. **Intelligent-Tiering:** Automatic cost optimization

### S3 Encryption Options
1. **SSE-S3:** AWS-managed keys (AES-256)
2. **SSE-KMS:** AWS KMS managed keys (audit trail, key rotation)
3. **SSE-C:** Customer-provided keys
4. **Client-side:** Encrypt before upload

### Lifecycle Rules
- Transition actions: Move between storage classes
- Expiration actions: Delete objects after specified time
- Can apply to current and previous versions
- Can filter by prefix or tags

## Prerequisites

- AWS Account
- AWS CLI configured
- Basic understanding of S3
- KMS permissions for encrypted buckets

## Deployment Options

### Option 1: CloudFormation (Recommended)

```bash
cd lab-11-s3-lifecycle

# Deploy using CloudFormation
aws cloudformation create-stack \
  --stack-name lab11-s3-lifecycle \
  --template-body file://cloudformation/template.yaml \
  --parameters ParameterKey=EnvironmentName,ParameterValue=Lab11 \
  --capabilities CAPABILITY_IAM \
  --region us-east-1

# Wait for completion
aws cloudformation wait stack-create-complete \
  --stack-name lab11-s3-lifecycle \
  --region us-east-1

# Get outputs
aws cloudformation describe-stacks \
  --stack-name lab11-s3-lifecycle \
  --query 'Stacks[0].Outputs' \
  --region us-east-1
```

### Option 2: Terraform

```bash
cd lab-11-s3-lifecycle/terraform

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
cd lab-11-s3-lifecycle
./scripts/deploy.sh
```

## Testing & Validation

```bash
# Run validation tests
./scripts/test.sh

# Expected validations:
# ✓ S3 bucket created with versioning enabled
# ✓ Lifecycle rules configured correctly
# ✓ Bucket policy enforces HTTPS
# ✓ KMS encryption enabled
# ✓ IAM policies created
# ✓ Object upload and versioning works
# ✓ Storage class transitions configured
```

## Manual Verification Steps

### 1. Verify Bucket Configuration

```bash
# Get bucket name from stack outputs
BUCKET_NAME=$(aws cloudformation describe-stacks \
  --stack-name lab11-s3-lifecycle \
  --query 'Stacks[0].Outputs[?OutputKey==`MainBucketName`].OutputValue' \
  --output text)

# Check versioning status
aws s3api get-bucket-versioning --bucket $BUCKET_NAME

# Check encryption
aws s3api get-bucket-encryption --bucket $BUCKET_NAME

# Check lifecycle configuration
aws s3api get-bucket-lifecycle-configuration --bucket $BUCKET_NAME
```

### 2. Test Object Versioning

```bash
# Upload a file
echo "Version 1" > test.txt
aws s3 cp test.txt s3://$BUCKET_NAME/test.txt

# Upload same file with different content
echo "Version 2" > test.txt
aws s3 cp test.txt s3://$BUCKET_NAME/test.txt

# List all versions
aws s3api list-object-versions --bucket $BUCKET_NAME --prefix test.txt

# Retrieve specific version
VERSION_ID=$(aws s3api list-object-versions \
  --bucket $BUCKET_NAME \
  --prefix test.txt \
  --query 'Versions[1].VersionId' \
  --output text)

aws s3api get-object \
  --bucket $BUCKET_NAME \
  --key test.txt \
  --version-id $VERSION_ID \
  test-v1.txt

cat test-v1.txt  # Should show "Version 1"
```

### 3. Test Bucket Policy

```bash
# This should fail (no HTTPS)
aws s3api get-object \
  --bucket $BUCKET_NAME \
  --key test.txt \
  test-download.txt \
  --no-sign-request

# This should succeed (with credentials)
aws s3api get-object \
  --bucket $BUCKET_NAME \
  --key test.txt \
  test-download.txt
```

### 4. Verify Lifecycle Rules

```bash
# Check lifecycle configuration
aws s3api get-bucket-lifecycle-configuration \
  --bucket $BUCKET_NAME \
  --output json

# Add tags to test tag-based lifecycle
aws s3api put-object-tagging \
  --bucket $BUCKET_NAME \
  --key test.txt \
  --tagging 'TagSet=[{Key=Lifecycle,Value=Archive}]'
```

### 5. Test Encryption

```bash
# Upload object with default encryption
aws s3 cp test.txt s3://$BUCKET_NAME/encrypted-test.txt

# Check object metadata
aws s3api head-object \
  --bucket $BUCKET_NAME \
  --key encrypted-test.txt

# Should show ServerSideEncryption: aws:kms
```

## Cost Estimation

```bash
# Run cost calculator
python3 cost-calculator/estimate.py

# Expected monthly cost breakdown:
# Storage Costs (assuming 1 TB):
# - S3 Standard (500 GB): ~$11.50/month
# - S3 Standard-IA (300 GB): ~$7.50/month
# - Glacier Flexible (200 GB): ~$0.80/month
#
# Request Costs (moderate usage):
# - PUT/COPY/POST: ~$0.50/month
# - GET/SELECT: ~$0.40/month
#
# KMS Costs:
# - Key storage: $1/month
# - API requests: ~$0.10/month
#
# Data Transfer:
# - First 1 GB out: Free
# - Next 10 TB: $0.09/GB
#
# Total: ~$22-25/month (1 TB scenario)
# Lab usage (minimal): <$1/month
```

## Cleanup

```bash
# Option 1: Automated cleanup
./scripts/cleanup.sh

# Option 2: CloudFormation
# Note: Must empty bucket first
BUCKET_NAME=$(aws cloudformation describe-stacks \
  --stack-name lab11-s3-lifecycle \
  --query 'Stacks[0].Outputs[?OutputKey==`MainBucketName`].OutputValue' \
  --output text)

# Delete all versions
aws s3api delete-objects \
  --bucket $BUCKET_NAME \
  --delete "$(aws s3api list-object-versions \
    --bucket $BUCKET_NAME \
    --output json \
    --query '{Objects: Versions[].{Key:Key,VersionId:VersionId}}')"

# Delete stack
aws cloudformation delete-stack --stack-name lab11-s3-lifecycle

# Option 3: Terraform
cd terraform
terraform destroy -auto-approve
```

## Common Issues & Troubleshooting

### Issue: Cannot enable MFA Delete
**Solution:** MFA Delete can only be enabled by the root account and requires AWS CLI with MFA

### Issue: Bucket policy denies access
**Solution:** Ensure you're using HTTPS and proper IAM permissions

### Issue: Lifecycle rules not working
**Solution:** Lifecycle transitions require minimum storage duration (e.g., 30 days for IA)

### Issue: KMS key access denied
**Solution:** Check KMS key policy allows your IAM user/role

### Issue: Cannot delete bucket - "Bucket not empty"
**Solution:** Delete all object versions and delete markers first

## Key Takeaways for SAA-C03 Exam

1. **Versioning:** Cannot be disabled once enabled, only suspended
2. **Lifecycle Rules:** Minimum 30 days in Standard before transitioning to IA
3. **Storage Classes:**
   - Standard-IA: 30-day minimum, retrieval fees
   - Glacier: Different retrieval options (expedited, standard, bulk)
   - Deep Archive: Lowest cost, 12-hour retrieval
4. **Encryption:** Server-side encryption is free, but KMS has costs
5. **Bucket Policies:** Use for cross-account access and enforce security requirements
6. **Cost Optimization:** Use lifecycle policies to automatically tier data
7. **MFA Delete:** Requires root account with MFA for changes
8. **Object Lock:** WORM (Write Once Read Many) for compliance
9. **Intelligent-Tiering:** Automatic optimization for unknown access patterns
10. **Delete Markers:** Versioned deletes create markers, not actual deletion

## Real-World Use Cases

1. **Media Company:** Store millions of images/videos with automatic archival
2. **Healthcare:** Compliance requirements with Object Lock and versioning
3. **Financial Services:** Retain records for 7 years in Glacier Deep Archive
4. **Backup Solution:** Version control with automatic lifecycle management
5. **Data Lake:** Intelligent-Tiering for varying access patterns

## Next Steps

- **Lab 12:** S3 Cross-Region Replication and Transfer Acceleration
- **Lab 15:** Compare S3 with EFS and EBS for different use cases
- **Lab 17:** Use S3 events to trigger Lambda functions

## Additional Resources

- [S3 Versioning](https://docs.aws.amazon.com/AmazonS3/latest/userguide/Versioning.html)
- [S3 Lifecycle](https://docs.aws.amazon.com/AmazonS3/latest/userguide/object-lifecycle-mgmt.html)
- [S3 Encryption](https://docs.aws.amazon.com/AmazonS3/latest/userguide/serv-side-encryption.html)
- [S3 Storage Classes](https://aws.amazon.com/s3/storage-classes/)
- [S3 Bucket Policies](https://docs.aws.amazon.com/AmazonS3/latest/userguide/bucket-policies.html)

## Practice Questions

See `exam-questions/questions.md` for 10 SAA-C03 practice questions related to this lab.
