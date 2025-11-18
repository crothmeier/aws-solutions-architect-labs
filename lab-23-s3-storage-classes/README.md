# Lab 23: S3 Storage Class Analysis and Intelligent-Tiering

**Difficulty:** Intermediate
**Estimated Time:** 60 minutes
**Cost:** ~$2-5/month (storage costs vary by class)

## Objectives

1. Understand all S3 storage classes and use cases
2. Implement S3 Storage Class Analysis
3. Configure S3 Intelligent-Tiering
4. Create lifecycle policies for all storage classes
5. Use S3 Glacier and Deep Archive for long-term storage
6. Compare costs across storage classes
7. Implement automated storage optimization
8. Monitor storage metrics with CloudWatch

## Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                     S3 Storage Classes                          │
│                                                                 │
│  Upload → Standard → Analysis → Lifecycle Policies             │
│                                                                 │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │ S3 Standard (Hot Data)                                   │  │
│  │ - Frequent access                                        │  │
│  │ - $0.023/GB/month                                        │  │
│  │ - 11 9s durability                                       │  │
│  └──────────────┬───────────────────────────────────────────┘  │
│                 │ (After 30 days of analysis)                  │
│  ┌──────────────▼───────────────────────────────────────────┐  │
│  │ S3 Intelligent-Tiering                                   │  │
│  │ - Automatic cost optimization                            │  │
│  │ - Monitors access patterns                               │  │
│  │ - Moves between tiers automatically                      │  │
│  │ - $0.0025/1000 objects monitoring fee                    │  │
│  └──────────────┬───────────────────────────────────────────┘  │
│                 │                                              │
│  ┌──────────────▼───────────────────────────────────────────┐  │
│  │ S3 Standard-IA (Infrequent Access)                       │  │
│  │ - 30+ days no access                                     │  │
│  │ - $0.0125/GB/month                                       │  │
│  │ - Retrieval fee: $0.01/GB                                │  │
│  └──────────────┬───────────────────────────────────────────┘  │
│                 │ (After 90 days)                              │
│  ┌──────────────▼───────────────────────────────────────────┐  │
│  │ S3 Glacier Instant Retrieval                             │  │
│  │ - Rarely accessed (quarterly)                            │  │
│  │ - $0.004/GB/month                                        │  │
│  │ - Millisecond retrieval                                  │  │
│  └──────────────┬───────────────────────────────────────────┘  │
│                 │ (After 180 days)                             │
│  ┌──────────────▼───────────────────────────────────────────┐  │
│  │ S3 Glacier Flexible Retrieval                            │  │
│  │ - Long-term archive                                      │  │
│  │ - $0.0036/GB/month                                       │  │
│  │ - 1-5 min or 3-5 hours retrieval                         │  │
│  └──────────────┬───────────────────────────────────────────┘  │
│                 │ (After 365 days)                             │
│  ┌──────────────▼───────────────────────────────────────────┐  │
│  │ S3 Glacier Deep Archive                                  │  │
│  │ - Coldest storage (7-10 years)                           │  │
│  │ - $0.00099/GB/month (cheapest)                           │  │
│  │ - 12 hours retrieval                                     │  │
│  └──────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────┘
```

## Key Concepts

### Storage Classes
- **S3 Standard**: Frequently accessed data (99.99% availability)
- **S3 Intelligent-Tiering**: Automatic optimization, unknown/changing access patterns
- **S3 Standard-IA**: Infrequent access (monthly), 99.9% availability
- **S3 One Zone-IA**: Infrequent access, single AZ (99.5% availability)
- **S3 Glacier Instant**: Millisecond retrieval, quarterly access
- **S3 Glacier Flexible**: 1-5 minutes to hours retrieval
- **S3 Glacier Deep Archive**: 12 hours retrieval, lowest cost

### Cost Comparison (1TB/month)
- Standard: $23.00
- Intelligent-Tiering: $15-23 (depends on access)
- Standard-IA: $12.50
- One Zone-IA: $10.00
- Glacier Instant: $4.00
- Glacier Flexible: $3.60
- Deep Archive: $0.99

### Storage Class Analysis
- Analyzes access patterns for 30+ days
- Recommends Standard-IA or One Zone-IA
- Exports data to S3 for analysis
- Updates daily
- Free service

### Lifecycle Policies
- Automate transitions between storage classes
- Expire/delete objects after specified time
- Filter by prefix or tags
- Reduce manual effort
- Immediate cost savings

## Deployment

```bash
cd lab-23-s3-storage-classes
./scripts/deploy.sh
```

## Testing

```bash
./scripts/test.sh
# Uploads sample data, creates lifecycle policies, monitors transitions
```

## Cost Calculator

```bash
python3 cost-calculator/estimate.py
# Shows cost comparison across all storage classes
```

## Cleanup

```bash
./scripts/cleanup.sh
```

## Practice Questions

See `exam-questions/questions.md` for 10 SAA-C03 practice questions.

## Additional Resources

- [S3 Storage Classes](https://aws.amazon.com/s3/storage-classes/)
- [S3 Intelligent-Tiering](https://aws.amazon.com/s3/storage-classes/intelligent-tiering/)
- [S3 Lifecycle Policies](https://docs.aws.amazon.com/AmazonS3/latest/userguide/object-lifecycle-mgmt.html)
