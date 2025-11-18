# Lab 18: Step Functions for Workflow Orchestration

**Difficulty:** Advanced
**Estimated Time:** 75 minutes
**Cost:** ~$0.20/hour

## Objectives

By completing this lab, you will:

1. Create state machines using AWS Step Functions
2. Integrate Lambda, DynamoDB, and SNS in workflows
3. Implement error handling, retries, and timeouts
4. Use parallel and choice states for complex workflows
5. Handle long-running processes with callbacks
6. Implement human approval workflows
7. Monitor and debug state machine executions
8. Understand state machine patterns for real-world scenarios

## Architecture Diagram

```
┌──────────────────────────────────────────────────────────────────────┐
│                    Step Functions State Machine                      │
│                    (Order Processing Workflow)                       │
│                                                                       │
│  Start                                                                │
│    │                                                                  │
│    ▼                                                                  │
│  ┌─────────────────┐                                                 │
│  │ Validate Order  │ (Lambda)                                        │
│  └────────┬────────┘                                                 │
│           │                                                           │
│     Valid │ Invalid                                                   │
│  ┌────────┴────────┐                                                 │
│  │  Choice State   │                                                 │
│  └────┬────────┬───┘                                                 │
│       │        │                                                      │
│       │        └──────►(Error Handling)                              │
│       │                                                               │
│       ▼                                                               │
│  ┌─────────────────┐                                                 │
│  │ Parallel State  │                                                 │
│  └────┬────────┬───┘                                                 │
│       │        │                                                      │
│  ┌────▼───┐ ┌─▼──────────┐                                          │
│  │Process │ │ Check      │                                          │
│  │Payment │ │ Inventory  │ (Both run in parallel)                   │
│  └────┬───┘ └─┬──────────┘                                          │
│       │       │                                                       │
│       └───┬───┘                                                       │
│           │                                                           │
│           ▼                                                           │
│  ┌──────────────────┐                                                │
│  │ Update DynamoDB  │                                                │
│  └────────┬─────────┘                                                │
│           │                                                           │
│           ▼                                                           │
│  ┌──────────────────┐                                                │
│  │ Wait for Approval│ (Manual approval via SNS)                     │
│  │ (Task Token)     │                                                │
│  └────────┬─────────┘                                                │
│           │                                                           │
│     Approved │ Rejected                                              │
│  ┌───────────┴─────┐                                                 │
│  │  Choice State   │                                                 │
│  └────┬──────┬─────┘                                                 │
│       │      │                                                        │
│       │      └─────►(Cancel Order)                                   │
│       │                                                               │
│       ▼                                                               │
│  ┌──────────────┐                                                    │
│  │ Ship Order   │ (Lambda)                                           │
│  └──────┬───────┘                                                    │
│         │                                                             │
│         ▼                                                             │
│  ┌──────────────┐                                                    │
│  │ Send SNS     │                                                    │
│  │ Notification │                                                    │
│  └──────┬───────┘                                                    │
│         │                                                             │
│         ▼                                                             │
│       Success                                                         │
│                                                                       │
│  Error Handling: Retry with exponential backoff, Catch, DLQ          │
└───────────────────────────────────────────────────────────────────────┘
```

## Key Concepts

### State Machine Types
- **Standard Workflows:** Long-running (up to 1 year), exactly-once execution
- **Express Workflows:** High-volume, short duration (<5 min), at-least-once

### State Types
- **Task:** Execute work (Lambda, DynamoDB, SNS, etc.)
- **Choice:** Branch based on conditions
- **Parallel:** Execute branches concurrently
- **Wait:** Delay for fixed time or until timestamp
- **Pass:** Pass input to output (testing/debugging)
- **Map:** Iterate over array items
- **Succeed/Fail:** Terminal states

### Error Handling
- **Retry:** Automatic retry with backoff
- **Catch:** Handle specific errors
- **Timeouts:** Prevent indefinite execution

### Task Token
- Enable callbacks for human approval
- Wait for external process completion
- Useful for long-running operations

## Prerequisites

- Completed Lab 16 (Lambda) and Lab 17 (S3/DynamoDB)
- Understanding of state machines and workflows
- Familiarity with JSON for state machine definitions

## Deployment Options

### Option 1: CloudFormation
```bash
cd lab-18-step-functions
aws cloudformation create-stack \
  --stack-name lab18-step-functions \
  --template-body file://cloudformation/template.yaml \
  --capabilities CAPABILITY_IAM \
  --region us-east-1
```

### Option 2: Terraform
```bash
cd lab-18-step-functions/terraform
terraform init && terraform apply -auto-approve
```

### Option 3: Automated Script
```bash
./scripts/deploy.sh
```

## Testing & Validation

```bash
./scripts/test.sh

# Manual test: Start execution
aws stepfunctions start-execution \
  --state-machine-arn <STATE_MACHINE_ARN> \
  --input '{"orderId":"12345","items":[{"id":"A","qty":2}],"total":99.99}'

# Check execution status
aws stepfunctions describe-execution --execution-arn <EXECUTION_ARN>
```

## Use Cases

1. **Order Processing:** Validate → Process payment → Update inventory → Ship
2. **ETL Pipeline:** Extract → Transform → Load with error handling
3. **Image Processing:** Upload → Resize → Watermark → Optimize
4. **Data Validation:** Parse → Validate → Enrich → Store
5. **Human Approval:** Submit → Review → Approve/Reject → Execute

## Cost Estimation

```bash
python3 cost-calculator/estimate.py

# Standard Workflows: $0.025 per 1,000 state transitions
# Express Workflows: $1.00 per 1M requests + duration charges
```

## Best Practices

1. **Use Express for High Volume:** Express workflows for synchronous, short tasks
2. **Implement Proper Error Handling:** Always use Retry and Catch
3. **Avoid Tight Loops:** Use Map state instead of recursive states
4. **Monitor Executions:** Enable CloudWatch Logs and X-Ray
5. **Version State Machines:** Create new versions for changes

## Cleanup

```bash
./scripts/cleanup.sh
```

## Key Takeaways for SAA-C03

1. **Workflow Orchestration:** Step Functions vs SWF vs direct Lambda chains
2. **Error Handling:** Retry policies, catch blocks, timeouts
3. **State Types:** Know when to use each state type
4. **Integration:** Native integrations with 200+ AWS services
5. **Pricing Model:** Standard vs Express workflows
6. **Use Cases:** Long-running processes, coordination, human approval

## Next Steps

- **Lab 19:** EventBridge with Lambda and SNS Integration
- **Lab 20:** Complete Serverless Web Application

## Additional Resources

- [Step Functions Developer Guide](https://docs.aws.amazon.com/step-functions/)
- [Workflow Studio](https://aws.amazon.com/step-functions/workflow-studio/)
- [Step Functions Patterns](https://serverlessland.com/patterns)

## Practice Questions

See `exam-questions/questions.md` for 10 SAA-C03 practice questions.
