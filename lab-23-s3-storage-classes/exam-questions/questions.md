# Lab 23: Practice Exam Questions

## SAA-C03 Practice Questions - S3 Storage Classes and Lifecycle Management

### Question 1
A company stores 100 TB of log files in S3 Standard. Files are accessed frequently for the first 30 days, occasionally for the next 60 days, and rarely accessed after 90 days but must be retained for 7 years for compliance. What is the MOST cost-effective storage strategy?

A. Keep all files in S3 Standard
B. Use S3 Intelligent-Tiering for all files
C. Lifecycle policy: Standard (0-30d) → Standard-IA (30-90d) → Glacier Flexible (90d+)
D. Lifecycle policy: Standard (0-30d) → One Zone-IA (30-90d) → Deep Archive (90d+)

**Answer: C**

**Explanation:**
This scenario requires:
- **Days 0-30**: S3 Standard (frequent access)
- **Days 30-90**: S3 Standard-IA (infrequent access, multi-AZ for durability)
- **Days 90+**: S3 Glacier Flexible (long-term archive with reasonable retrieval)

Option D uses One Zone-IA which only provides 99.5% availability and stores in single AZ - not ideal for compliance data requiring high durability.

Cost comparison (100 TB):
- Standard (all): $2,300/month
- With lifecycle (C): ~$600/month (74% savings)

**Domain:** Cost-Optimized Architectures (20%)

---

### Question 2
What is S3 Intelligent-Tiering best suited for?

A. Data with known access patterns
B. Data with unknown or changing access patterns
C. Data that must be retrieved in milliseconds
D. Data accessed once per year

**Answer: B**

**Explanation:**
S3 Intelligent-Tiering automatically moves objects between access tiers based on changing patterns:
- Frequent Access tier (first 30 days)
- Infrequent Access tier (30+ days no access)
- Archive Instant Access (90+ days)
- Archive Access (optional, 90-730+ days)

Best for: Unknown/changing patterns, eliminates manual lifecycle management
Cost: Monitoring fee of $0.0025 per 1,000 objects
Savings: Automatic optimization without retrieval fees

**Domain:** Cost-Optimized Architectures (20%)

---

### Question 3
A company needs to store data that must be retrieved within milliseconds but is accessed only quarterly. Which storage class provides the lowest cost while meeting requirements?

A. S3 Standard
B. S3 Standard-IA
C. S3 Glacier Instant Retrieval
D. S3 Glacier Flexible Retrieval

**Answer: C**

**Explanation:**
S3 Glacier Instant Retrieval:
- **Millisecond retrieval** (meets requirement)
- **Designed for quarterly access** (matches pattern)
- **~70% cheaper** than Standard-IA ($0.004/GB vs $0.0125/GB)
- Minimum storage duration: 90 days

Options comparison:
- Standard: Too expensive for quarterly access
- Standard-IA: More expensive than Glacier Instant
- Glacier Flexible: 1-5 hours retrieval (doesn't meet millisecond requirement)

**Domain:** Cost-Optimized Architectures (20%)

---

### Question 4
What is the minimum storage duration for S3 Standard-IA before deleting objects without penalty?

A. 7 days
B. 30 days
C. 90 days
D. 180 days

**Answer: B**

**Explanation:**
S3 storage class minimum durations:
- **S3 Standard-IA**: 30 days
- **S3 One Zone-IA**: 30 days
- **S3 Glacier Instant**: 90 days
- **S3 Glacier Flexible**: 90 days
- **S3 Glacier Deep Archive**: 180 days

Deleting before minimum duration incurs charges for the full minimum period.

**Domain:** Cost-Optimized Architectures (20%)

---

### Question 5
Which S3 storage class offers the lowest storage cost per GB?

A. S3 Standard-IA
B. S3 Glacier Instant Retrieval
C. S3 Glacier Flexible Retrieval
D. S3 Glacier Deep Archive

**Answer: D**

**Explanation:**
Storage costs (per GB/month, us-east-1):
- Standard: $0.023
- Standard-IA: $0.0125
- Glacier Instant: $0.004
- Glacier Flexible: $0.0036
- **Deep Archive: $0.00099** (LOWEST)

Deep Archive trade-offs:
- Lowest cost but 12-hour retrieval time
- Best for: Compliance archives, long-term backups
- Use cases: 7-10 year retention requirements

**Domain:** Cost-Optimized Architectures (20%)

---

### Question 6
A lifecycle policy transitions objects from Standard to Standard-IA after 30 days. An object is uploaded and deleted after 25 days. What charges apply?

A. Only S3 Standard storage for 25 days
B. S3 Standard for 30 days minimum
C. S3 Standard for 25 days + early deletion fee
D. No storage charges after deletion

**Answer: A**

**Explanation:**
Key points:
- Lifecycle transition happens **after** 30 days
- Object deleted at day 25 (before transition)
- **No transition occurred** - object stayed in Standard
- Standard has no minimum duration
- Charges: Only 25 days of Standard storage

If object had been in Standard-IA, deletion before 30 days would incur early deletion fees.

**Domain:** Cost-Optimized Architectures (20%)

---

### Question 7
Which service analyzes S3 access patterns and recommends when to transition objects to Standard-IA or One Zone-IA?

A. AWS Cost Explorer
B. S3 Storage Class Analysis
C. S3 Intelligent-Tiering
D. AWS Compute Optimizer

**Answer: B**

**Explanation:**
S3 Storage Class Analysis:
- Analyzes access patterns for 30+ days
- Recommends transitions to Standard-IA or One Zone-IA
- Exports data to S3 for further analysis
- Updates daily
- Free service
- Helps create optimal lifecycle policies

Not to be confused with:
- S3 Intelligent-Tiering: Automatic transitions (doesn't recommend)
- Cost Explorer: Cost analysis (not access patterns)
- Compute Optimizer: EC2 recommendations

**Domain:** Cost-Optimized Architectures (20%)

---

### Question 8
A company needs 99.99% availability for S3 stored data. Which storage classes meet this requirement? (Choose TWO)

A. S3 Standard
B. S3 Standard-IA
C. S3 One Zone-IA
D. S3 Glacier Instant Retrieval
E. S3 Intelligent-Tiering

**Answer: A, E**

**Explanation:**
S3 Availability SLAs:
- **S3 Standard**: 99.99% ✓
- **S3 Intelligent-Tiering**: 99.99% ✓  
- S3 Standard-IA: 99.9%
- S3 One Zone-IA: 99.5%
- S3 Glacier Instant: 99.9%

Note: All provide 99.999999999% (11 9's) durability
Availability vs Durability:
- Durability: Data won't be lost
- Availability: Data can be accessed when needed

**Domain:** Design Resilient Architectures (26%)

---

### Question 9
What is the retrieval time for S3 Glacier Flexible Retrieval using Expedited retrieval?

A. Milliseconds
B. 1-5 minutes
C. 3-5 hours
D. 12 hours

**Answer: B**

**Explanation:**
S3 Glacier Flexible Retrieval options:
- **Expedited**: 1-5 minutes (highest cost)
- **Standard**: 3-5 hours (moderate cost)
- **Bulk**: 5-12 hours (lowest cost)

Comparison with other classes:
- Glacier Instant: Milliseconds
- Glacier Flexible: Minutes to hours (configurable)
- Deep Archive: 12 hours (Standard) or 48 hours (Bulk)

**Domain:** Cost-Optimized Architectures (20%)

---

### Question 10
A company wants to automatically optimize S3 costs for data with unpredictable access patterns without manual lifecycle policies. They need sub-second retrieval. Which solution is MOST appropriate?

A. S3 Standard with manual monitoring
B. S3 Intelligent-Tiering
C. S3 Glacier Instant Retrieval
D. S3 Standard-IA with lifecycle policies

**Answer: B**

**Explanation:**
S3 Intelligent-Tiering is perfect for this scenario:
- **Automatic optimization** (no manual policies needed)
- **Unpredictable patterns** (monitors and adapts)
- **Millisecond retrieval** (meets sub-second requirement)
- No retrieval fees
- Small monitoring fee: $0.0025/1,000 objects

Tiers in Intelligent-Tiering:
1. Frequent Access (first 30 days)
2. Infrequent Access (30+ days)
3. Archive Instant Access (90+ days, optional)
4. Archive Access (90-730+ days, optional)
5. Deep Archive Access (180-730+ days, optional)

**Domain:** Cost-Optimized Architectures (20%)

---

## Score Interpretation

- **9-10 correct:** Excellent understanding of S3 storage optimization
- **7-8 correct:** Good grasp, review missed concepts
- **5-6 correct:** Adequate, needs more practice
- **Below 5:** Review Lab 23 and S3 documentation

## Key Topics Covered

1. S3 storage class selection
2. Lifecycle policy design
3. Cost optimization strategies
4. Minimum storage durations
5. Retrieval times and costs
6. S3 Intelligent-Tiering
7. Storage Class Analysis
8. Availability vs durability

## Next Steps

- Complete Lab 24 for Reserved Instances
- Review S3 pricing calculator
- Practice lifecycle policy creation
