# Lab 14: DynamoDB with Global Tables and DAX

**Difficulty:** Advanced
**Estimated Time:** 75 minutes
**Cost:** ~$0.40/hour

## Objectives

By completing this lab, you will:

1. Create DynamoDB tables with GSI and LSI
2. Enable DynamoDB Streams for change data capture
3. Configure Global Tables for multi-region replication
4. Deploy DAX (DynamoDB Accelerator) for caching
5. Implement DynamoDB auto-scaling
6. Use PartiQL for SQL-like queries
7. Understand on-demand vs provisioned capacity
8. Implement point-in-time recovery and backups

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────────┐
│                         Multi-Region DynamoDB                        │
│                                                                     │
│  ┌──────────────────────────┐      ┌─────────────────────────────┐ │
│  │   us-east-1 (Primary)    │      │   eu-west-1 (Replica)       │ │
│  │                          │      │                             │ │
│  │  ┌────────────────────┐  │      │  ┌───────────────────────┐  │ │
│  │  │ DynamoDB Table     │◄─┼──────┼─►│ DynamoDB Replica      │  │ │
│  │  │ (Global Table)     │  │Global│  │ (Auto-sync)           │  │ │
│  │  │                    │  │Table │  │                       │  │ │
│  │  │ - PK: UserId       │  │Repl  │  │ - Same Schema         │  │ │
│  │  │ - SK: Timestamp    │  │      │  │ - Local reads         │  │ │
│  │  │ - GSI: Email       │  │      │  │ - Multi-master        │  │ │
│  │  │ - LSI: Status      │  │      │  │   writes              │  │ │
│  │  └──────┬─────────────┘  │      │  └───────────────────────┘  │ │
│  │         │                │      │                             │ │
│  │         │ Streams        │      │                             │ │
│  │         ▼                │      │                             │ │
│  │  ┌────────────────────┐  │      │                             │ │
│  │  │ DynamoDB Streams   │  │      │                             │ │
│  │  │ (Change Events)    │  │      │                             │ │
│  │  └──────┬─────────────┘  │      │                             │ │
│  │         │                │      │                             │ │
│  │         ▼                │      │                             │ │
│  │  ┌────────────────────┐  │      │                             │ │
│  │  │ Lambda Functions   │  │      │                             │ │
│  │  │ (Event Processing) │  │      │                             │ │
│  │  └────────────────────┘  │      │                             │ │
│  │                          │      │                             │ │
│  │  ┌────────────────────┐  │      │                             │ │
│  │  │ DAX Cluster        │  │      │                             │ │
│  │  │ (In-memory cache)  │  │      │                             │ │
│  │  │ - Microsecond      │  │      │                             │ │
│  │  │   latency          │  │      │                             │ │
│  │  │ - Item & Query     │  │      │                             │ │
│  │  │   caching          │  │      │                             │ │
│  │  │ - 3-node cluster   │  │      │                             │ │
│  │  └────────────────────┘  │      │                             │ │
│  └──────────────────────────┘      └─────────────────────────────┘ │
│                                                                     │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │                   Application Layer                         │   │
│  │  ┌───────────┐  ┌──────────┐  ┌──────────┐  ┌────────────┐ │   │
│  │  │ API GW    │──│ Lambda   │──│   DAX    │──│ DynamoDB   │ │   │
│  │  │           │  │ Functions│  │ (Cache)  │  │            │ │   │
│  │  └───────────┘  └──────────┘  └──────────┘  └────────────┘ │   │
│  │                                                             │   │
│  │  Read Path: API GW → Lambda → DAX → DynamoDB (cache miss)  │   │
│  │  Write Path: API GW → Lambda → DynamoDB (DAX bypass)       │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │                   Features & Capabilities                    │   │
│  │  - Auto-scaling (Read/Write Capacity)                       │   │
│  │  - Point-in-Time Recovery (35 days)                         │   │
│  │  - On-Demand Backups                                        │   │
│  │  - Encryption at rest (KMS)                                 │   │
│  │  - Time To Live (TTL) for auto-deletion                     │   │
│  │  - CloudWatch Metrics & Alarms                              │   │
│  └─────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

## Key Concepts

### DynamoDB Basics
- **NoSQL:** Key-value and document database
- **Fully managed:** No servers to manage
- **Performance:** Single-digit millisecond latency
- **Scalability:** Automatic scaling to petabytes

### Primary Keys
1. **Partition Key (PK):** Hash key for data distribution
2. **Sort Key (SK):** Range key for ordering within partition
3. **Composite Key:** PK + SK for flexible queries

### Secondary Indexes
1. **Global Secondary Index (GSI):**
   - Different PK and SK than table
   - Spans all partitions
   - Eventually consistent
   - Own provisioned throughput

2. **Local Secondary Index (LSI):**
   - Same PK, different SK
   - Created at table creation (cannot add later)
   - Shares provisioned throughput
   - Strongly consistent reads

### DynamoDB Streams
- Ordered stream of item-level changes
- Retention: 24 hours
- Triggers: Lambda functions
- Use cases: Replication, analytics, notifications

### Global Tables
- Multi-region, multi-master replication
- Active-active: Write to any region
- Automatic conflict resolution (last writer wins)
- Sub-second replication latency
- Requires Streams enabled

### DAX (DynamoDB Accelerator)
- In-memory caching layer
- Microsecond response times
- Write-through cache
- Compatible with existing DynamoDB APIs
- Cluster: 1-10 nodes (Multi-AZ)

### Capacity Modes
1. **Provisioned:**
   - Set RCU/WCU manually or auto-scaling
   - Predictable workloads
   - Cost-effective for steady traffic

2. **On-Demand:**
   - Pay-per-request
   - Unpredictable workloads
   - No capacity planning
   - Higher cost per request

## Prerequisites

- AWS Account
- AWS CLI configured
- Basic understanding of NoSQL concepts
- Python or Node.js for sample code

## Deployment Options

### Option 1: CloudFormation

```bash
cd lab-14-dynamodb-global

aws cloudformation create-stack \
  --stack-name lab14-dynamodb \
  --template-body file://cloudformation/template.yaml \
  --parameters ParameterKey=EnvironmentName,ParameterValue=Lab14 \
  --capabilities CAPABILITY_IAM \
  --region us-east-1

aws cloudformation wait stack-create-complete \
  --stack-name lab14-dynamodb \
  --region us-east-1
```

### Option 2: Terraform

```bash
cd lab-14-dynamodb-global/terraform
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
# ✓ DynamoDB table created
# ✓ GSI and LSI configured
# ✓ Streams enabled
# ✓ Global Tables configured
# ✓ DAX cluster running
# ✓ Auto-scaling enabled
# ✓ PITR enabled
```

## Cost Estimation

```bash
python3 cost-calculator/estimate.py

# Expected monthly costs:
# On-Demand Table:
# - 1M writes: ~$1.25
# - 1M reads: ~$0.25
#
# Provisioned Table (10 RCU, 10 WCU):
# - Base: ~$5/month
# - Storage (1 GB): $0.25/month
#
# Global Tables (2 regions):
# - Replication: 2x write costs
#
# DAX Cluster (3x dax.t3.small):
# - ~$100/month
#
# Total: $100-150/month (with DAX)
# Lab minimal: <$5
```

## Cleanup

```bash
./scripts/cleanup.sh
# Or
aws cloudformation delete-stack --stack-name lab14-dynamodb
```

## Key Takeaways for SAA-C03 Exam

1. **DynamoDB:** Fully managed NoSQL, millisecond latency
2. **GSI vs LSI:** GSI anytime, LSI at creation only
3. **Global Tables:** Multi-region, multi-master, sub-second replication
4. **DAX:** Microsecond caching, write-through
5. **Streams:** 24-hour retention, trigger Lambda
6. **On-Demand vs Provisioned:** Unpredictable vs predictable workloads
7. **PITR:** 35 days point-in-time recovery
8. **Auto-scaling:** Automatic RCU/WCU adjustment
9. **TTL:** Auto-delete expired items (free)
10. **PartiQL:** SQL-like query language

## Real-World Use Cases

1. **Gaming:** Player profiles, leaderboards, session data
2. **IoT:** Time-series data, device telemetry
3. **Mobile:** User profiles, preferences, app state
4. **E-commerce:** Shopping carts, order history
5. **Financial:** Transaction records, account ledgers

## Next Steps

- **Lab 15:** Compare DynamoDB with other storage options
- **Advanced:** DynamoDB Transactions and Batch Operations

## Practice Questions

See `exam-questions/questions.md` for 10 SAA-C03 practice questions.
