# Lab 13: Practice Exam Questions

## SAA-C03 Practice Questions - RDS Multi-AZ and Read Replicas

### Question 1
What is the primary purpose of RDS Multi-AZ deployment?

A. Scale read workloads
B. High availability and automatic failover
C. Improve database performance
D. Reduce costs

**Answer: B**

**Explanation:** Multi-AZ provides high availability through synchronous replication and automatic failover (60-120s). The standby is NOT accessible for reads. For read scaling, use Read Replicas.

**Domain:** Design Resilient Architectures (26%)

---

### Question 2
A company needs to scale read workloads for their RDS database. What should they implement?

A. Multi-AZ deployment
B. Read Replicas
C. Larger instance size
D. Database caching with ElastiCache

**Answer: B**

**Explanation:** Read Replicas provide asynchronous replication for read scaling. Up to 15 replicas allowed. Multi-AZ is for HA, not read scaling.

**Domain:** Design High-Performing Architectures (24%)

---

### Question 3
During RDS Multi-AZ failover, what happens to the database endpoint?

A. Endpoint changes to standby instance
B. Endpoint DNS record updated to point to standby
C. Application must manually connect to new endpoint
D. Endpoint becomes unavailable

**Answer: B**

**Explanation:** DNS endpoint remains the same. AWS updates DNS record to point to standby (now promoted to primary). Applications automatically reconnect.

**Domain:** Design Resilient Architectures (26%)

---

### Question 4
What is the difference between automated backups and manual snapshots in RDS?

A. Automated backups enable point-in-time recovery
B. Manual snapshots are deleted automatically
C. Automated backups are kept forever
D. No difference

**Answer: A**

**Explanation:**
- Automated: Daily + transaction logs, point-in-time recovery, retention 0-35 days
- Manual: User-initiated, kept until deleted, no point-in-time recovery

**Domain:** Design Resilient Architectures (26%)

---

### Question 5
An RDS instance needs encryption enabled. When must encryption be configured?

A. Any time after creation
B. Only at creation time
C. Only after first snapshot
D. During first backup

**Answer: B**

**Explanation:** Encryption must be enabled at creation. Cannot enable/disable after. To encrypt existing: snapshot, copy with encryption, restore.

**Domain:** Design Secure Architectures (30%)

---

### Question 6
How long does typical RDS Multi-AZ failover take?

A. 5-10 seconds
B. 60-120 seconds
C. 5-10 minutes
D. Instantaneous

**Answer: B**

**Explanation:** Automatic failover typically completes in 60-120 seconds. Factors: DNS TTL, transaction commit time, network conditions.

**Domain:** Design Resilient Architectures (26%)

---

### Question 7
A Read Replica is experiencing high replication lag. What could be the cause?

A. High write load on primary
B. Network issues between AZs
C. Undersized replica instance
D. All of the above

**Answer: D**

**Explanation:** Replication lag causes: high primary load, network issues, small replica instance, long-running transactions.

**Domain:** Design High-Performing Architectures (24%)

---

### Question 8
Can RDS Read Replicas be promoted to standalone databases?

A. No, replicas are permanently read-only
B. Yes, but only in same AZ
C. Yes, promotion breaks replication
D. Only with manual snapshots

**Answer: C**

**Explanation:** Read Replicas can be promoted to standalone, independent databases. Breaks replication from source. Used for DR or database cloning.

**Domain:** Design Resilient Architectures (26%)

---

### Question 9
What is the maximum retention period for RDS automated backups?

A. 7 days
B. 14 days
C. 30 days
D. 35 days

**Answer: D**

**Explanation:** Automated backups: 0-35 days retention (default: 7). Setting to 0 disables automated backups. Manual snapshots: unlimited retention.

**Domain:** Design Resilient Architectures (26%)

---

### Question 10
Which RDS feature provides connection pooling for serverless applications?

A. Multi-AZ
B. Read Replicas
C. RDS Proxy
D. ElastiCache

**Answer: C**

**Explanation:** RDS Proxy provides connection pooling, reducing database load from Lambda and serverless applications. Improves scalability and reduces failover time.

**Domain:** Design High-Performing Architectures (24%)

---

## Key Topics Covered

1. Multi-AZ vs Read Replicas
2. Automatic failover mechanisms
3. Backup and restore strategies
4. Encryption requirements
5. Replication lag and performance
6. Read Replica promotion
7. Connection pooling with RDS Proxy
8. High availability best practices

## Next Steps

- Complete Lab 14 for DynamoDB Global Tables
- Practice failover scenarios
- Review RDS pricing and cost optimization
