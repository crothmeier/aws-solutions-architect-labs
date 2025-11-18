# Lab 12: Practice Exam Questions

## SAA-C03 Practice Questions - S3 Replication and Transfer Acceleration

### Question 1
A company needs to replicate S3 objects from us-east-1 to eu-west-1 for disaster recovery. What are the prerequisites for S3 Cross-Region Replication? (Choose TWO)

A. Both buckets must have versioning enabled
B. Both buckets must be in the same AWS account
C. Both buckets must have the same name
D. An IAM role with replication permissions must be configured
E. Both buckets must use the same storage class

**Answer: A, D**

**Explanation:**
CRR Requirements:
- Versioning must be enabled on both source and destination buckets
- IAM role with permissions to replicate objects
- Buckets must be in different regions
- Can be in different accounts (with proper permissions)
- Storage classes can differ

**Domain:** Design Resilient Architectures (26%)

---

### Question 2
After enabling S3 Cross-Region Replication, a user notices that existing objects are not being replicated. What is the reason?

A. Replication requires 24 hours to start
B. Existing objects must be uploaded again
C. By default, replication only applies to new objects after enabling
D. Versioning must be suspended and re-enabled

**Answer: C**

**Explanation:**
S3 Replication behavior:
- Only new objects uploaded after enabling replication are replicated
- Existing objects are NOT automatically replicated
- Use S3 Batch Replication to replicate existing objects
- Lifecycle policies don't trigger replication

**Domain:** Design Resilient Architectures (26%)

---

### Question 3
A company uses S3 Transfer Acceleration for faster uploads from Asia to us-east-1. When would Transfer Acceleration provide the MOST benefit?

A. Uploading from same region as bucket
B. Uploading small files (<1MB)
C. Uploading large files from distant locations
D. Downloading objects from S3

**Answer: C**

**Explanation:**
Transfer Acceleration benefits:
- Large files (>10MB recommended)
- Long distances from bucket region
- Uses CloudFront edge locations
- Not beneficial for same-region transfers

Cost: $0.04-$0.08 per GB extra

**Domain:** Design High-Performing Architectures (24%)

---

### Question 4
An application requires 99.99% of replicated objects to arrive within 15 minutes. Which S3 feature provides this SLA?

A. S3 Standard replication (default)
B. S3 Replication Time Control (RTC)
C. S3 Transfer Acceleration
D. S3 Intelligent-Tiering

**Answer: B**

**Explanation:**
S3 Replication Time Control (RTC):
- 99.99% SLA for replication within 15 minutes
- CloudWatch metrics for monitoring
- Additional cost: $0.015 per GB replicated
- Provides replication visibility

Without RTC: Most objects replicate in minutes, but no SLA

**Domain:** Design High-Performing Architectures (24%)

---

### Question 5
A bucket has CRR enabled with delete marker replication disabled. What happens when an object is deleted in the source bucket?

A. Object is deleted in destination bucket
B. Delete marker created in destination bucket
C. Object remains in destination bucket
D. Replication fails with error

**Answer: C**

**Explanation:**
Delete behavior with CRR:
- Delete marker replication is OPTIONAL (disabled by default)
- When disabled: Delete marker not replicated, object stays in destination
- When enabled: Delete marker replicated, object appears deleted
- Permanent deletes (version delete) are NEVER replicated

Use case: Protection against accidental deletion

**Domain:** Design Resilient Architectures (26%)

---

### Question 6
Which S3 feature allows querying data without downloading the entire object?

A. S3 Transfer Acceleration
B. S3 Select
C. S3 Batch Operations
D. S3 Inventory

**Answer: B**

**Explanation:**
S3 Select:
- Query using SQL-like expressions
- Works on CSV, JSON, Parquet
- Reduces data transfer costs
- Faster than downloading entire file

Cost: $0.002 per GB scanned, $0.0007 per GB returned

**Domain:** Design Cost-Optimized Architectures (20%)

---

### Question 7
A company needs to aggregate logs from multiple S3 buckets into one bucket in the same region. What should they use?

A. Cross-Region Replication (CRR)
B. Same-Region Replication (SRR)
C. S3 Batch Copy
D. AWS DataSync

**Answer: B**

**Explanation:**
Same-Region Replication (SRR) use cases:
- Log aggregation within region
- Compliance copies with different encryption
- Replication between production and test
- Lower cost than CRR ($0.01/GB vs $0.02/GB)

Requirements same as CRR: Versioning, IAM role

**Domain:** Design Cost-Optimized Architectures (20%)

---

### Question 8
An S3 bucket with KMS encryption has CRR enabled, but replication is failing. What is the MOST likely cause?

A. KMS keys cannot be used with replication
B. Replication role lacks KMS permissions
C. Versioning is not enabled
D. Bucket policy blocks replication

**Answer: B**

**Explanation:**
KMS with replication requires:
- Source: kms:Decrypt on source key
- Destination: kms:Encrypt, kms:GenerateDataKey on destination key
- IAM replication role with both permissions

Common issue: Missing KMS permissions in replication role

**Domain:** Design Secure Architectures (30%)

---

### Question 9
What is the difference between S3 CRR and S3 SRR?

A. CRR is for different regions, SRR is for same region
B. CRR costs more than SRR
C. CRR provides compliance benefits, SRR does not
D. A and B only

**Answer: D**

**Explanation:**
CRR vs SRR:

**CRR (Cross-Region):**
- Different regions
- $0.02/GB transfer cost
- Disaster recovery, compliance, latency

**SRR (Same-Region):**
- Same region
- $0.01/GB transfer cost
- Log aggregation, compliance, test/prod

Both provide compliance benefits and have same requirements

**Domain:** Design Cost-Optimized Architectures (20%)

---

### Question 10
A company wants to compare upload speeds with and without Transfer Acceleration. What tool can they use?

A. S3 Transfer Acceleration Speed Comparison tool
B. CloudWatch metrics
C. S3 Performance logs
D. AWS Trusted Advisor

**Answer: A**

**Explanation:**
AWS provides S3 Transfer Acceleration Speed Comparison tool:
- URL: s3-accelerate-speedtest.s3-accelerate.amazonaws.com
- Tests upload speeds to different regions
- Compares standard vs accelerated endpoints
- Helps decide if acceleration is worth the cost

Enable acceleration: `aws s3api put-bucket-accelerate-configuration --bucket BUCKET --accelerate-configuration Status=Enabled`

**Domain:** Design High-Performing Architectures (24%)

---

## Key Topics Covered

1. S3 CRR/SRR requirements and behavior
2. Replication of existing vs new objects
3. Transfer Acceleration use cases
4. Replication Time Control (RTC)
5. Delete marker replication
6. S3 Select for efficient querying
7. Same-Region vs Cross-Region Replication
8. KMS encryption with replication
9. Cost optimization strategies
10. Performance testing tools

## Next Steps

- Complete Lab 13 for RDS Multi-AZ
- Review S3 lifecycle policies in Lab 11
- Practice replication scenarios in AWS Console
