# Lab 15: EBS, EFS, and Storage Gateway Comparison

**Difficulty:** Intermediate
**Estimated Time:** 60 minutes
**Cost:** ~$0.25/hour

## Objectives

By completing this lab, you will:

1. Deploy EC2 instances with various EBS volume types (gp3, io2, st1, sc1)
2. Set up Amazon EFS for shared file storage across multiple instances
3. Compare performance characteristics of different storage options
4. Understand use cases for each storage type
5. Implement EBS snapshots and lifecycle management
6. Configure EFS access points and lifecycle policies
7. Understand Storage Gateway concepts (File, Volume, Tape)
8. Learn when to use EBS vs EFS vs S3 vs Storage Gateway

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────────┐
│                       AWS Cloud - VPC (10.0.0.0/16)                 │
│                                                                     │
│  ┌──────────────────────────────────────────────────────────────┐  │
│  │                    Availability Zone 1                       │  │
│  │  ┌────────────────────────────────────────────────────────┐  │  │
│  │  │ EC2 Instance 1 (Web Server)                            │  │  │
│  │  │                                                        │  │  │
│  │  │  ┌──────────────┐  ┌──────────────┐  ┌─────────────┐  │  │  │
│  │  │  │ Root Volume  │  │ Data Volume  │  │ EFS Mount   │  │  │  │
│  │  │  │ gp3 (30 GB)  │  │ io2 (100 GB) │  │ /mnt/efs    │  │  │  │
│  │  │  │ Boot disk    │  │ Database     │  │ Shared data │  │  │  │
│  │  │  │ 3000 IOPS    │  │ 10000 IOPS   │  │             │  │  │  │
│  │  │  └──────────────┘  └──────────────┘  └──────┬──────┘  │  │  │
│  │  │                                              │         │  │  │
│  │  └──────────────────────────────────────────────┼─────────┘  │  │
│  └─────────────────────────────────────────────────┼────────────┘  │
│                                                    │               │
│  ┌──────────────────────────────────────────────────┼────────────┐ │
│  │                    Availability Zone 2           │            │ │
│  │  ┌──────────────────────────────────────────────┼──────────┐ │ │
│  │  │ EC2 Instance 2 (App Server)                  │          │ │ │
│  │  │                                              │          │ │ │
│  │  │  ┌──────────────┐  ┌──────────────┐  ┌──────▼────────┐ │ │ │
│  │  │  │ Root Volume  │  │ Archive Vol  │  │ EFS Mount     │ │ │ │
│  │  │  │ gp3 (30 GB)  │  │ sc1 (500 GB) │  │ /mnt/efs      │ │ │ │
│  │  │  │ Boot disk    │  │ Cold storage │  │ Shared data   │ │ │ │
│  │  │  └──────────────┘  └──────────────┘  └───────────────┘ │ │ │
│  │  │                                                        │ │ │ │
│  │  └────────────────────────────────────────────────────────┘ │ │
│  └─────────────────────────────────────────────────────────────┘ │
│                                                                   │
│  ┌─────────────────────────────────────────────────────────────┐ │
│  │                  Amazon EFS File System                     │ │
│  │  ┌─────────────────────────────────────────────────────┐   │ │
│  │  │ Shared Storage (Elastic, Scales Automatically)      │   │ │
│  │  │ - Multi-AZ by default                               │   │ │
│  │  │ - NFS protocol                                      │   │ │
│  │  │ - Concurrent access from multiple instances         │   │ │
│  │  │ - Lifecycle policies (IA after 30 days)             │   │ │
│  │  │ - Performance modes: General Purpose, Max I/O       │   │ │
│  │  │ - Throughput modes: Bursting, Provisioned          │   │ │
│  │  └─────────────────────────────────────────────────────┘   │ │
│  └─────────────────────────────────────────────────────────────┘ │
│                                                                   │
│  ┌─────────────────────────────────────────────────────────────┐ │
│  │                   EBS Snapshot Lifecycle                    │ │
│  │  - Automated snapshots every 24 hours                       │ │
│  │  - Retain for 7 days                                        │ │
│  │  - Copy to another region for DR                            │ │
│  │  - Fast Snapshot Restore for quick recovery                 │ │
│  └─────────────────────────────────────────────────────────────┘ │
└───────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────┐
│                    Storage Gateway (Conceptual)                     │
│                                                                     │
│  ┌──────────────────┐  ┌──────────────────┐  ┌──────────────────┐  │
│  │ File Gateway     │  │ Volume Gateway   │  │ Tape Gateway     │  │
│  │ (NFS/SMB to S3)  │  │ (iSCSI to S3)    │  │ (VTL to Glacier) │  │
│  │                  │  │                  │  │                  │  │
│  │ Use: File shares │  │ Use: Block vols  │  │ Use: Backups     │  │
│  │ Cache: Local     │  │ Mode: Cached/    │  │ Target: Glacier  │  │
│  │ Store: S3        │  │       Stored     │  │ Protocol: iSCSI  │  │
│  └──────────────────┘  └──────────────────┘  └──────────────────┘  │
└─────────────────────────────────────────────────────────────────────┘
```

## Key Concepts

### EBS (Elastic Block Store) Volume Types

#### 1. **gp3 (General Purpose SSD)**
- **Use Cases:** Boot volumes, dev/test, virtual desktops
- **Performance:** 3,000 IOPS baseline, 125 MB/s throughput
- **Max:** 16,000 IOPS, 1,000 MB/s (configurable independently)
- **Cost:** $0.08/GB-month
- **Best for:** Most workloads, balanced price/performance

#### 2. **io2 (Provisioned IOPS SSD)**
- **Use Cases:** Databases (MySQL, PostgreSQL, MongoDB)
- **Performance:** Up to 64,000 IOPS, 1,000 MB/s
- **Durability:** 99.999% (vs 99.9% for gp3)
- **Cost:** $0.125/GB + $0.065 per provisioned IOPS
- **Best for:** Mission-critical, I/O-intensive databases

#### 3. **st1 (Throughput Optimized HDD)**
- **Use Cases:** Big data, data warehouses, log processing
- **Performance:** 500 IOPS max, 500 MB/s throughput
- **Cost:** $0.045/GB-month
- **Best for:** Frequently accessed, throughput-intensive workloads
- **Note:** Cannot be boot volume

#### 4. **sc1 (Cold HDD)**
- **Use Cases:** Infrequently accessed data, lowest cost
- **Performance:** 250 IOPS max, 250 MB/s throughput
- **Cost:** $0.015/GB-month
- **Best for:** Archive, cold storage
- **Note:** Cannot be boot volume

### Amazon EFS (Elastic File System)

**Characteristics:**
- **Protocol:** NFS v4.1
- **Accessibility:** Multi-AZ, concurrent access from 1000s of instances
- **Scaling:** Automatic, elastic (grows/shrinks automatically)
- **Performance Modes:**
  - General Purpose: Low latency (default)
  - Max I/O: Higher latency, higher throughput for parallel workloads

**Throughput Modes:**
- **Bursting:** Scales with file system size
- **Provisioned:** Set throughput independent of size

**Storage Classes:**
- **Standard:** Frequently accessed
- **Infrequent Access (IA):** Lower cost, retrieval fee

**Use Cases:**
- Content management systems
- Web serving
- Shared development environments
- Container storage
- Big data analytics

### Storage Gateway

#### 1. **File Gateway**
- **Protocol:** NFS/SMB
- **Storage:** S3 (Standard, IA, Glacier)
- **Cache:** Local for frequently accessed files
- **Use Case:** Migrate file shares to cloud, tiered storage

#### 2. **Volume Gateway**
- **Protocol:** iSCSI
- **Modes:**
  - **Cached:** Hot data local, full copy in S3
  - **Stored:** Full copy local, async backup to S3
- **Use Case:** Block storage backup, disaster recovery

#### 3. **Tape Gateway**
- **Protocol:** iSCSI VTL (Virtual Tape Library)
- **Storage:** Glacier for archival
- **Use Case:** Replace physical tape infrastructure

## Comparison Matrix

| Feature | EBS | EFS | S3 | Storage Gateway |
|---------|-----|-----|----|----|
| **Type** | Block | File | Object | Hybrid |
| **Protocol** | iSCSI | NFS | HTTP/S | NFS/SMB/iSCSI |
| **Multi-AZ** | No (single AZ) | Yes | Yes | Yes (cloud) |
| **Concurrent Access** | Single instance* | Thousands | Unlimited | Multiple |
| **Scaling** | Manual resize | Automatic | Unlimited | Depends on mode |
| **Latency** | Lowest | Low | Higher | Medium |
| **Cost ($/GB/month)** | $0.08-$0.125 | $0.30 | $0.023 | Varies |
| **Use Case** | Boot volumes, DBs | Shared files | Objects, backups | Hybrid cloud |

*Multi-attach available for io1/io2 in same AZ

## Prerequisites

- AWS Account
- AWS CLI configured
- VPC with public/private subnets
- SSH key pair for EC2 access

## Deployment Options

### Option 1: CloudFormation

```bash
cd lab-15-storage-comparison

aws cloudformation create-stack \
  --stack-name lab15-storage \
  --template-body file://cloudformation/template.yaml \
  --parameters ParameterKey=EnvironmentName,ParameterValue=Lab15 \
                ParameterKey=KeyName,ParameterValue=your-key-name \
  --capabilities CAPABILITY_IAM \
  --region us-east-1

aws cloudformation wait stack-create-complete \
  --stack-name lab15-storage \
  --region us-east-1
```

### Option 2: Terraform

```bash
cd lab-15-storage-comparison/terraform
terraform init
terraform apply -auto-approve
```

### Option 3: Script

```bash
./scripts/deploy.sh
```

## Testing & Validation

```bash
./scripts/test.sh

# Expected validations:
# ✓ EBS volumes created and attached
# ✓ EFS file system created and mounted
# ✓ Performance tests completed
# ✓ Snapshot created successfully
# ✓ Multi-instance EFS access works
```

## Performance Testing

```bash
# Test on EBS gp3
sudo dd if=/dev/zero of=/mnt/ebs-gp3/testfile bs=1M count=1000 oflag=direct

# Test on EBS io2
sudo dd if=/dev/zero of=/mnt/ebs-io2/testfile bs=1M count=1000 oflag=direct

# Test on EFS
sudo dd if=/dev/zero of=/mnt/efs/testfile bs=1M count=1000

# Compare results
```

## Cost Estimation

```bash
python3 cost-calculator/estimate.py

# Expected monthly costs:
# EBS gp3 (100 GB): ~$8/month
# EBS io2 (100 GB, 10K IOPS): ~$78/month
# EBS st1 (500 GB): ~$22.50/month
# EBS sc1 (500 GB): ~$7.50/month
# EFS Standard (100 GB): ~$30/month
# EFS IA (100 GB): ~$2.50/month
#
# Total (example deployment): ~$150/month
# Lab minimal: <$5 for few hours
```

## Cleanup

```bash
./scripts/cleanup.sh
```

## Key Takeaways for SAA-C03 Exam

1. **EBS:** Block storage, single AZ, attached to single instance (except io1/io2 multi-attach)
2. **EFS:** File storage, multi-AZ, concurrent access from multiple instances
3. **S3:** Object storage, unlimited scale, accessed via HTTP/S
4. **gp3:** Default choice, balanced performance, cost-effective
5. **io2:** High-performance databases, mission-critical
6. **st1/sc1:** Cannot be boot volumes, for throughput/cost optimization
7. **EFS Performance:** General Purpose (default) vs Max I/O (parallel)
8. **EFS Throughput:** Bursting vs Provisioned
9. **Storage Gateway:** Hybrid cloud, connects on-prem to AWS
10. **Instance Store:** Temporary, lost on stop/termination (ephemeral)

## Real-World Use Cases

1. **Web Application:** EBS gp3 for OS, EFS for shared content, S3 for static assets
2. **Database Server:** EBS io2 for data files, gp3 for logs, EFS for shared configs
3. **Big Data Analytics:** EBS st1 for processing, S3 for data lake, EFS for shared scripts
4. **Archive System:** S3 Glacier for long-term, Storage Gateway Tape for legacy systems
5. **Hybrid Cloud:** Storage Gateway File Gateway for on-prem to S3 migration

## Next Steps

- Review other labs for complete SAA-C03 preparation
- Practice choosing appropriate storage for scenarios
- Understand cost trade-offs between storage types

## Additional Resources

- [EBS Volume Types](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/ebs-volume-types.html)
- [Amazon EFS](https://docs.aws.amazon.com/efs/latest/ug/whatisefs.html)
- [Storage Gateway](https://docs.aws.amazon.com/storagegateway/latest/userguide/WhatIsStorageGateway.html)

## Practice Questions

See `exam-questions/questions.md` for 10 SAA-C03 practice questions.
