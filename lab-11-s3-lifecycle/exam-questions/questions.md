# Lab 11: Practice Exam Questions

## SAA-C03 Practice Questions - S3 Lifecycle, Versioning, and Encryption

### Question 1
A company stores medical records in S3 that must be retained for 7 years for compliance. The records are frequently accessed for the first 30 days, occasionally accessed for the next 90 days, and rarely accessed after that. The company wants to minimize storage costs while maintaining compliance. What is the MOST cost-effective solution?

A. Store all objects in S3 Standard and enable versioning
B. Use S3 Intelligent-Tiering for all objects
C. Use lifecycle policies to transition objects: 30 days to Standard-IA, 90 days to Glacier, 7 years delete
D. Store all objects in S3 Glacier Deep Archive immediately

**Answer: C**

**Explanation:**
The most cost-effective solution uses lifecycle policies to automatically transition objects through storage classes based on access patterns:
- First 30 days: S3 Standard (frequent access)
- 30-90 days: S3 Standard-IA (occasional access)
- After 90 days: S3 Glacier (long-term retention, low cost)
- After 7 years: Delete (compliance requirement met)

Option A: Keeping everything in Standard is expensive for long-term storage
Option B: Intelligent-Tiering charges monitoring fees and may not be optimal for predictable access patterns
Option D: Glacier Deep Archive has 12-hour retrieval time, not suitable for first 30 days

**Domain:** Design Cost-Optimized Architectures (20%)

---

### Question 2
A company has enabled versioning on an S3 bucket. A user accidentally deletes an important file. What happens to the file, and how can it be recovered?

A. The file is permanently deleted and cannot be recovered
B. A delete marker is created; the file can be recovered by deleting the delete marker
C. The file is moved to a deleted-items folder within the bucket
D. AWS automatically restores the file after 24 hours

**Answer: B**

**Explanation:**
When versioning is enabled and an object is "deleted":
- S3 creates a delete marker (a new version with no content)
- The object is not actually deleted; previous versions remain
- To recover: Delete the delete marker, and the latest version becomes current again
- You can also retrieve the object by specifying its version ID

Option A: Incorrect - versioning protects against accidental deletion
Option C: Incorrect - S3 doesn't use a deleted-items folder concept
Option D: Incorrect - AWS doesn't automatically restore files

**Domain:** Design Resilient Architectures (26%)

---

### Question 3
A Solutions Architect needs to implement encryption for an S3 bucket. The company requires audit trails for key usage and automatic key rotation. Which encryption option meets these requirements?

A. SSE-S3 (Server-Side Encryption with S3-managed keys)
B. SSE-KMS (Server-Side Encryption with AWS KMS)
C. SSE-C (Server-Side Encryption with Customer-provided keys)
D. Client-Side Encryption

**Answer: B**

**Explanation:**
SSE-KMS provides:
- Audit trails through AWS CloudTrail (tracks key usage)
- Automatic key rotation (can be enabled in KMS)
- Separate permissions for key usage and object access
- Compliance with regulatory requirements

Option A: SSE-S3 doesn't provide audit trails for individual key usage
Option C: SSE-C requires customer to manage keys and rotation
Option D: Client-side encryption requires customer to manage everything

**Domain:** Design Secure Architectures (30%)

---

### Question 4
A company's S3 bucket has the following lifecycle rule: transition objects to Standard-IA after 30 days. However, users report that objects transitioned after 30 days are still being charged at Standard rates. What is the MOST likely cause?

A. Lifecycle rules take 48 hours to become effective
B. Objects smaller than 128 KB are not eligible for Standard-IA
C. Versioning must be disabled for lifecycle rules to work
D. The bucket policy is overriding the lifecycle policy

**Answer: B**

**Explanation:**
S3 Standard-IA has requirements:
- Minimum object size: 128 KB (smaller objects charged for 128 KB)
- Minimum storage duration: 30 days
- Objects smaller than 128 KB will be charged as if they are 128 KB

Option A: Lifecycle rules typically apply within 24 hours
Option C: Versioning can be enabled with lifecycle rules
Option D: Bucket policies don't override lifecycle policies

**Domain:** Design Cost-Optimized Architectures (20%)

---

### Question 5
An application uploads objects to S3 with server-side encryption. A bucket policy denies all uploads that are not encrypted. What header must be included in PUT requests to comply with this policy?

A. x-amz-encryption: AES256
B. x-amz-server-side-encryption: AES256
C. Content-Encoding: encrypted
D. x-amz-encrypted: true

**Answer: B**

**Explanation:**
The correct header for server-side encryption is:
- `x-amz-server-side-encryption: AES256` (for SSE-S3)
- `x-amz-server-side-encryption: aws:kms` (for SSE-KMS)

Bucket policy to enforce encryption:
```json
{
  "Effect": "Deny",
  "Action": "s3:PutObject",
  "Condition": {
    "StringNotEquals": {
      "s3:x-amz-server-side-encryption": "aws:kms"
    }
  }
}
```

**Domain:** Design Secure Architectures (30%)

---

### Question 6
A company needs to ensure that objects in an S3 bucket cannot be deleted or modified for 1 year, even by the root account. Which S3 feature should be used?

A. S3 Versioning with MFA Delete
B. S3 Object Lock in Compliance mode
C. S3 Object Lock in Governance mode
D. S3 Bucket Policy denying delete operations

**Answer: B**

**Explanation:**
S3 Object Lock provides WORM (Write Once Read Many) capability:

**Compliance Mode:**
- Objects cannot be deleted or overwritten by ANY user, including root
- Retention period cannot be shortened
- Mode cannot be removed
- Best for regulatory compliance

**Governance Mode:**
- Users with special permissions can override
- Retention period can be changed
- Objects can be deleted with special permissions

Option A: MFA Delete helps but doesn't prevent deletion with MFA
Option D: Bucket policies can be changed by root account

**Domain:** Design Secure Architectures (30%)

---

### Question 7
A bucket contains 1 million objects averaging 100 KB each. The company wants to transition objects older than 90 days to Glacier. What is the MOST efficient way to implement this?

A. Write a Lambda function to check object age and move objects
B. Use S3 Batch Operations to move objects manually
C. Configure an S3 lifecycle policy with a transition rule
D. Use AWS DataSync to migrate objects to Glacier

**Answer: C**

**Explanation:**
S3 Lifecycle policies are the most efficient for automatic object transitions:
- Automatic: No manual intervention required
- Cost-effective: No Lambda or compute costs
- Scalable: Handles millions of objects
- Maintenance-free: Runs automatically on schedule

Configuration:
```yaml
Transition:
  Days: 90
  StorageClass: GLACIER
```

Option A: Lambda would be complex and costly for 1M objects
Option B: Batch Operations are manual, one-time operations
Option D: DataSync is for migration between storage systems

**Domain:** Design High-Performing Architectures (24%)

---

### Question 8
A company has enabled versioning on an S3 bucket 6 months ago. The bucket now contains millions of object versions, and storage costs are increasing. What is the MOST cost-effective solution to reduce costs while maintaining current versions?

A. Disable versioning on the bucket
B. Delete all previous versions manually
C. Configure a lifecycle rule to delete noncurrent versions after 30 days
D. Move the entire bucket to S3 Glacier

**Answer: C**

**Explanation:**
The most cost-effective solution is a lifecycle rule for noncurrent versions:

```yaml
NoncurrentVersionExpiration:
  NoncurrentDays: 30
```

This automatically deletes old versions while keeping:
- Current versions (latest)
- Recent previous versions (last 30 days)

Option A: Disabling versioning doesn't delete existing versions and stops future protection
Option B: Manual deletion is time-consuming and error-prone
Option D: Moving current versions to Glacier may impact access requirements

Alternative: Transition noncurrent versions to cheaper storage before deletion:
```yaml
NoncurrentVersionTransition:
  NoncurrentDays: 7
  StorageClass: GLACIER
```

**Domain:** Design Cost-Optimized Architectures (20%)

---

### Question 9
A Solutions Architect needs to enforce HTTPS for all requests to an S3 bucket. How can this be implemented?

A. Enable HTTPS in the bucket configuration settings
B. Use CloudFront with HTTPS required
C. Create a bucket policy that denies requests where aws:SecureTransport is false
D. Configure an AWS Config rule to check for HTTPS

**Answer: C**

**Explanation:**
Bucket policy to enforce HTTPS:

```json
{
  "Version": "2012-10-17",
  "Statement": [{
    "Effect": "Deny",
    "Principal": "*",
    "Action": "s3:*",
    "Resource": [
      "arn:aws:s3:::bucket-name",
      "arn:aws:s3:::bucket-name/*"
    ],
    "Condition": {
      "Bool": {
        "aws:SecureTransport": "false"
      }
    }
  }]
}
```

This denies any request not using HTTPS (SSL/TLS).

Option A: No such bucket configuration setting exists
Option B: CloudFront helps but doesn't enforce at bucket level
Option D: Config can monitor but not enforce

**Domain:** Design Secure Architectures (30%)

---

### Question 10
A company uses S3 Intelligent-Tiering for a data lake with unpredictable access patterns. After reviewing costs, they notice objects are frequently moving between access tiers. What is causing unnecessary costs?

A. Objects smaller than 128 KB
B. Monitoring and automation fees for small objects
C. Frequent access pattern changes
D. All of the above

**Answer: D**

**Explanation:**
S3 Intelligent-Tiering costs include:
1. **Storage costs:** Same as Standard for frequent access tier
2. **Monitoring fee:** $0.0025 per 1,000 objects monitored
3. **Minimum object size:** 128 KB (smaller objects still charged)
4. **Transition costs:** Frequent tier changes don't incur additional fees

For small objects (<128 KB) or very small datasets, Intelligent-Tiering may cost more than Standard due to monitoring fees.

**Cost optimization:**
- Use for objects ≥128 KB
- Best for objects >128 KB with unpredictable access
- Consider lifecycle policies for predictable patterns
- Archive tiers: 90 days (Archive), 180 days (Deep Archive)

**When to use Intelligent-Tiering:**
- Unknown or changing access patterns
- Large objects (>128 KB)
- Long-lived objects (months to years)
- Want automatic optimization without management

**When NOT to use:**
- Known access patterns (use lifecycle rules)
- Many small objects (<128 KB)
- Short-lived objects (<30 days)

**Domain:** Design Cost-Optimized Architectures (20%)

---

## Score Interpretation

- **9-10 correct:** Excellent understanding of S3 lifecycle and versioning
- **7-8 correct:** Good grasp, review encryption and lifecycle concepts
- **5-6 correct:** Adequate, practice more with S3 features
- **Below 5:** Review Lab 11 materials and AWS S3 documentation

## Key Topics Covered

1. S3 Lifecycle policies and transitions
2. S3 Versioning and delete markers
3. S3 Encryption options (SSE-S3, SSE-KMS, SSE-C)
4. S3 Object Lock (Compliance vs Governance)
5. S3 Storage classes and cost optimization
6. S3 Bucket policies for security
7. S3 Intelligent-Tiering use cases
8. Noncurrent version management
9. HTTPS enforcement
10. Cost optimization strategies

## Next Steps

- Complete Lab 12 to learn about S3 Cross-Region Replication
- Practice creating lifecycle policies in AWS Console
- Review [S3 Storage Classes](https://aws.amazon.com/s3/storage-classes/)
- Experiment with S3 encryption options
