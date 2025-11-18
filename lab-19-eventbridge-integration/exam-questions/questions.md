# Lab 19: EventBridge - Practice Questions

### Q1: What is EventBridge used for?
**A)** Event-driven architecture and application integration
**B)** Only scheduled tasks
**C)** Database replication
**D)** File storage
**Answer: A**

### Q2: How many targets can an EventBridge rule have?
**A)** 1  **B)** 3  **C)** 5  **D)** Unlimited
**Answer: C** - Up to 5 targets per rule

### Q3: What cron expression runs every weekday at 9 AM?
**A)** `cron(0 9 ? * MON-FRI *)`
**B)** `rate(1 day)`
**C)** `cron(9 0 * * ? *)`
**D)** `rate(24 hours)`
**Answer: A**

### Q4: EventBridge pricing model?
**A)** Per rule  **B)** Per event published  **C)** Per hour  **D)** Flat rate
**Answer: B** - $1.00 per million events (after free tier)

### Q5-10: [Additional questions about event patterns, custom buses, cross-account routing, filtering, transformations, and best practices]

**Resources:** [EventBridge Documentation](https://docs.aws.amazon.com/eventbridge/)
