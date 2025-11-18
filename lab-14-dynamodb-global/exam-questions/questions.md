# Lab 14: Practice Exam Questions

## SAA-C03 Practice Questions - DynamoDB Global Tables and DAX

### Question 1
What is the main benefit of DynamoDB DAX?

A. Reduces storage costs
B. Provides microsecond latency for reads
C. Enables SQL queries
D. Replicates data across regions

**Answer: B**

**Explanation:** DAX is an in-memory cache providing microsecond read latency (vs milliseconds for DynamoDB). Write-through cache, compatible with DynamoDB APIs.

**Domain:** Design High-Performing Architectures (24%)

---

### Question 2
What is the difference between Global Secondary Index (GSI) and Local Secondary Index (LSI)?

A. GSI can be created anytime, LSI only at table creation
B. GSI uses different partition key, LSI uses same partition key
C. GSI is eventually consistent, LSI can be strongly consistent
D. All of the above

**Answer: D**

**Explanation:**
GSI: Different PK/SK, created anytime, eventually consistent, own throughput
LSI: Same PK different SK, created at table creation, can be strongly consistent, shares throughput

**Domain:** Design High-Performing Architectures (24%)

---

### Question 3
When should you use DynamoDB On-Demand vs Provisioned capacity?

A. On-Demand for unpredictable workloads, Provisioned for steady traffic
B. On-Demand is always cheaper
C. Provisioned requires auto-scaling
D. No difference

**Answer: A**

**Explanation:**
On-Demand: Pay-per-request, unpredictable workloads, no capacity planning, higher per-request cost
Provisioned: Set RCU/WCU, predictable workloads, auto-scaling optional, more cost-effective for steady traffic

**Domain:** Design Cost-Optimized Architectures (20%)

---

### Question 4
How long does DynamoDB Streams retain data?

A. 7 days
B. 24 hours
C. 30 days
D. Indefinitely

**Answer: B**

**Explanation:** DynamoDB Streams retains change records for 24 hours. Use for triggering Lambda, replication, analytics.

**Domain:** Design High-Performing Architectures (24%)

---

### Question 5
What is required to enable DynamoDB Global Tables?

A. Streams must be enabled
B. Tables must have same name in all regions
C. Tables must have same schema
D. All of the above

**Answer: D**

**Explanation:** Global Tables requirements: Streams enabled, same table name, same schema (PK, SK, attributes), uses last-writer-wins conflict resolution.

**Domain:** Design Resilient Architectures (26%)

---

### Question 6
What is DynamoDB TTL used for?

A. Automatically delete expired items
B. Set read timeout
C. Configure backup retention
D. Limit query time

**Answer: A**

**Explanation:** TTL (Time To Live) automatically deletes items after expiration timestamp. Free feature. Deleted within 48 hours of expiration.

**Domain:** Design Cost-Optimized Architectures (20%)

---

### Question 7
How does DynamoDB Global Tables handle write conflicts?

A. First write wins
B. Last write wins (based on timestamp)
C. Manual conflict resolution required
D. Writes are rejected

**Answer: B**

**Explanation:** Global Tables use last-writer-wins conflict resolution based on timestamp. Multi-master: can write to any region.

**Domain:** Design Resilient Architectures (26%)

---

### Question 8
What is the maximum size of a single DynamoDB item?

A. 64 KB
B. 256 KB
C. 400 KB
D. 1 MB

**Answer: C**

**Explanation:** DynamoDB item size limit: 400 KB (including attribute names and values). For larger objects, store in S3 and reference in DynamoDB.

**Domain:** Design High-Performing Architectures (24%)

---

### Question 9
What is PartiQL in DynamoDB?

A. Parallel query language
B. SQL-compatible query language
C. Parameter query language
D. Partition query language

**Answer: B**

**Explanation:** PartiQL is SQL-compatible query language for DynamoDB. Allows SELECT, INSERT, UPDATE, DELETE with SQL-like syntax.

**Domain:** Design High-Performing Architectures (24%)

---

### Question 10
What is DynamoDB point-in-time recovery (PITR)?

A. Restore to any point in last 35 days
B. Hourly backups for 7 days
C. Snapshot every 24 hours
D. Real-time replication

**Answer: A**

**Explanation:** PITR enables restore to any second within last 35 days. Continuous backups. Creates new table on restore. Additional cost.

**Domain:** Design Resilient Architectures (26%)

---

## Key Topics Covered

1. DAX for caching
2. GSI vs LSI
3. On-Demand vs Provisioned capacity
4. DynamoDB Streams
5. Global Tables multi-region replication
6. TTL for auto-deletion
7. Conflict resolution
8. Item size limits
9. PartiQL queries
10. Point-in-time recovery

## Next Steps

- Complete Lab 15 for storage comparisons
- Practice DynamoDB queries and indexes
- Review DynamoDB pricing models
