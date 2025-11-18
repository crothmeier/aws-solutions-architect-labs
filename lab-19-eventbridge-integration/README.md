# Lab 19: EventBridge with Lambda and SNS Integration

**Difficulty:** Intermediate
**Estimated Time:** 60 minutes
**Cost:** ~$0.05/hour

## Objectives

1. Create EventBridge rules and event patterns
2. Route events to multiple targets (Lambda, SNS, SQS)
3. Implement scheduled events with cron expressions
4. Use custom event buses for application events
5. Transform events with input transformers
6. Monitor event delivery and handle failures
7. Implement cross-account event routing

## Architecture Diagram

```
┌────────────────────────────────────────────────────────────┐
│                     EventBridge                            │
│                                                            │
│  ┌──────────────┐         ┌──────────────┐               │
│  │ Default Bus  │         │ Custom Bus   │               │
│  └──────┬───────┘         └──────┬───────┘               │
│         │                        │                        │
│   ┌─────┴─────────┬──────────────┴────────┐              │
│   │               │                       │              │
│   ▼               ▼                       ▼              │
│ ┌──────┐      ┌──────┐              ┌──────┐            │
│ │ Rule │      │ Rule │              │ Rule │            │
│ │(EC2) │      │(Cron)│              │(App) │            │
│ └──┬───┘      └──┬───┘              └──┬───┘            │
│    │             │                      │                │
└────┼─────────────┼──────────────────────┼────────────────┘
     │             │                      │
     ▼             ▼                      ▼
┌─────────┐   ┌─────────┐         ┌──────────┐
│ Lambda  │   │ Lambda  │         │   SNS    │
│(Process)│   │(Report) │         │  Topic   │
└────┬────┘   └─────────┘         └────┬─────┘
     │                                  │
     ▼                                  ▼
┌─────────┐                       ┌──────────┐
│DynamoDB │                       │  Email   │
└─────────┘                       └──────────┘
```

## Key Concepts

### EventBridge
- Serverless event bus for application integration
- Supports AWS services, SaaS, custom applications
- Event filtering with pattern matching
- Multiple targets per rule (up to 5)

### Event Patterns
```json
{
  "source": ["aws.ec2"],
  "detail-type": ["EC2 Instance State-change Notification"],
  "detail": {
    "state": ["running", "terminated"]
  }
}
```

### Scheduled Events (Cron)
- `cron(0 12 * * ? *)` - Daily at 12:00 UTC
- `rate(5 minutes)` - Every 5 minutes

## Prerequisites

- Completed Lab 16 (Lambda)
- Understanding of event-driven architecture
- Familiarity with cron expressions

## Deployment

```bash
cd lab-19-eventbridge-integration
./scripts/deploy.sh
```

## Testing

```bash
./scripts/test.sh

# Manual: Send custom event
aws events put-events --entries '[{
  "Source": "custom.application",
  "DetailType": "Order Placed",
  "Detail": "{\"orderId\":\"12345\",\"amount\":99.99}"
}]'
```

## Cost Estimation

```bash
python3 cost-calculator/estimate.py
# EventBridge: First 1M events free, then $1.00 per million
```

## Practice Questions

See `exam-questions/questions.md` for 10 SAA-C03 practice questions.
