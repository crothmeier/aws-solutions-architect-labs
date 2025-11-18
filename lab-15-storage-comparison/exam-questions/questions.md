# Lab 15: Practice Exam Questions

## SAA-C03 Practice Questions - Storage Comparison

### Question 1
Which EBS volume type provides the highest IOPS performance?

A. gp3
B. io2
C. st1
D. sc1

**Answer: B**

**Explanation:** io2 provides up to 64,000 IOPS with 99.999% durability. gp3 max: 16,000 IOPS. st1/sc1 are HDD volumes optimized for throughput, not IOPS.

**Domain:** Design High-Performing Architectures (24%)

---

### Question 2
An application needs shared file storage accessible from multiple EC2 instances across different AZs. Which storage solution is most appropriate?

A. EBS with Multi-Attach
B. Amazon EFS
C. Instance Store
D. S3 with File Gateway

**Answer: B**

**Explanation:** EFS provides NFS-based shared file storage accessible from multiple instances across multiple AZs. EBS Multi-Attach only works in same AZ. Instance Store is ephemeral. S3 is object storage.

**Domain:** Design High-Performing Architectures (24%)

---

### Question 3
Which EBS volume types can be used as boot volumes? (Choose TWO)

A. gp3
B. io2
C. st1
D. sc1

**Answer: A, B**

**Explanation:** Only SSD volumes (gp2, gp3, io1, io2) can be boot volumes. HDD volumes (st1, sc1) cannot be boot volumes.

**Domain:** Design High-Performing Architectures (24%)

---

### Question 4
What is the maximum size of a single EBS volume?

A. 1 TB
B. 4 TB
C. 16 TB
D. 64 TB

**Answer: C**

**Explanation:** EBS volumes support up to 16 TB per volume. Can attach multiple volumes to increase total storage.

**Domain:** Design High-Performing Architectures (24%)

---

### Question 5
An application requires 100 TB of throughput-optimized storage for big data processing. What is the MOST cost-effective solution?

A. Multiple EBS gp3 volumes
B. EBS st1 (Throughput Optimized HDD)
C. EBS io2
D. Amazon EFS

**Answer: B**

**Explanation:** st1 is optimized for high-throughput workloads and is most cost-effective at $0.045/GB. Best for big data, data warehouses, log processing.

**Domain:** Design Cost-Optimized Architectures (20%)

---

### Question 6
What is the difference between EFS Performance Modes?

A. General Purpose provides low latency, Max I/O provides higher throughput
B. General Purpose is cheaper
C. Max I/O is required for encryption
D. No difference

**Answer: A**

**Explanation:**
- General Purpose: Low latency, default, max 7,000 file operations/sec
- Max I/O: Higher latency, higher aggregate throughput, 500,000+ file operations/sec

**Domain:** Design High-Performing Architectures (24%)

---

### Question 7
Which AWS Storage Gateway type provides NFS/SMB access to S3?

A. Volume Gateway
B. Tape Gateway
C. File Gateway
D. S3 Gateway

**Answer: C**

**Explanation:**
- File Gateway: NFS/SMB to S3
- Volume Gateway: iSCSI block storage
- Tape Gateway: Virtual tape library (VTL)

**Domain:** Design Hybrid Architectures

---

### Question 8
An EC2 instance is stopped. What happens to data on attached EBS volumes vs Instance Store?

A. Both persist
B. EBS persists, Instance Store lost
C. Both lost
D. Instance Store persists, EBS lost

**Answer: B**

**Explanation:** EBS volumes persist when instance is stopped. Instance Store (ephemeral) is lost on stop/terminate. EBS root volume can be configured to delete on termination.

**Domain:** Design High-Performing Architectures (24%)

---

### Question 9
What is the purpose of EBS Multi-Attach?

A. Attach volume to instances in multiple AZs
B. Attach volume to multiple instances in same AZ
C. Increase volume size
D. Improve performance

**Answer: B**

**Explanation:** EBS Multi-Attach (io1/io2 only) allows attaching volume to up to 16 instances in same AZ. Use case: clustered applications.

**Domain:** Design High-Performing Architectures (24%)

---

### Question 10
Which storage option provides the lowest cost per GB for infrequently accessed data?

A. EBS sc1
B. EFS Infrequent Access
C. S3 Glacier Deep Archive
D. S3 Standard-IA

**Answer: C**

**Explanation:**
- EBS sc1: $0.015/GB
- EFS IA: $0.025/GB
- S3 Glacier Deep Archive: $0.00099/GB (lowest)
- S3 Standard-IA: $0.0125/GB

**Domain:** Design Cost-Optimized Architectures (20%)

---

## Key Topics Covered

1. EBS volume types and performance
2. EFS vs EBS vs S3
3. Boot volume requirements
4. Storage Gateway types
5. Instance Store vs EBS
6. Cost optimization strategies
7. Multi-AZ accessibility
8. Performance modes
9. Multi-Attach capabilities
10. Archival storage options

## Comparison Summary

| Storage | Type | Multi-AZ | Cost/GB | Best Use Case |
|---------|------|----------|---------|---------------|
| EBS gp3 | Block | No | $0.08 | General purpose |
| EBS io2 | Block | No | $0.125 | High-performance DB |
| EBS st1 | Block | No | $0.045 | Big data |
| EBS sc1 | Block | No | $0.015 | Cold storage |
| EFS | File | Yes | $0.30 | Shared files |
| S3 | Object | Yes | $0.023 | Objects, backups |

## Next Steps

- Review all labs for comprehensive SAA-C03 preparation
- Practice storage selection for different scenarios
- Understand cost trade-offs
