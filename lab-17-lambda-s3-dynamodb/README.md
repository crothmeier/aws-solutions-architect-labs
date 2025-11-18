# Lab 17: Lambda with S3 Event Triggers and DynamoDB

**Difficulty:** Intermediate
**Estimated Time:** 60 minutes
**Cost:** ~$0.15/hour

## Objectives

By completing this lab, you will:

1. Configure S3 event notifications to trigger Lambda functions
2. Process S3 objects using Lambda (image processing, log analysis, etc.)
3. Store processed data in DynamoDB tables
4. Implement Dead Letter Queues (DLQ) for error handling
5. Configure Lambda concurrency settings and reserved capacity
6. Handle different S3 event types (ObjectCreated, ObjectRemoved)
7. Implement error handling and retry logic
8. Monitor S3-triggered Lambda functions with CloudWatch

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────────┐
│                         File Upload                                 │
│                              │                                      │
│                              ▼                                      │
│                      ┌───────────────┐                              │
│                      │   S3 Bucket   │                              │
│                      │   (Upload)    │                              │
│                      └───────┬───────┘                              │
│                              │                                      │
│                              │ S3 Event Notification                │
│                              │ (ObjectCreated:*)                    │
│                              ▼                                      │
│                      ┌───────────────────────┐                      │
│                      │  Lambda Function      │                      │
│                      │  (Process Upload)     │                      │
│                      │                       │                      │
│                      │  • Parse metadata     │                      │
│                      │  • Validate file      │                      │
│                      │  • Extract data       │                      │
│                      │  • Transform          │                      │
│                      └───────┬───────────────┘                      │
│                              │                                      │
│                    Success   │   Failure                            │
│                 ┌────────────┴────────────┐                         │
│                 │                         │                         │
│                 ▼                         ▼                         │
│        ┌────────────────┐       ┌────────────────┐                 │
│        │   DynamoDB     │       │   SQS DLQ      │                 │
│        │   Table        │       │   (Dead Letter │                 │
│        │   (Metadata)   │       │    Queue)      │                 │
│        └────────┬───────┘       └────────┬───────┘                 │
│                 │                         │                         │
│                 │                         │                         │
│                 │                         ▼                         │
│                 │                ┌────────────────┐                 │
│                 │                │  Lambda DLQ    │                 │
│                 │                │  Processor     │                 │
│                 │                │  (Error Alert) │                 │
│                 │                └────────┬───────┘                 │
│                 │                         │                         │
│                 │                         ▼                         │
│                 │                ┌────────────────┐                 │
│                 │                │   SNS Topic    │                 │
│                 │                │   (Alerts)     │                 │
│                 │                └────────────────┘                 │
│                 │                                                   │
│                 ▼                                                   │
│        ┌────────────────┐                                           │
│        │  S3 Processed  │                                           │
│        │  Bucket        │                                           │
│        │  (Archive)     │                                           │
│        └────────────────┘                                           │
│                                                                     │
│  Additional Features:                                               │
│  • Reserved concurrency: 100 executions                             │
│  • Maximum retry attempts: 2                                        │
│  • CloudWatch Logs with retention                                   │
│  • S3 versioning enabled                                            │
│  • Lifecycle policies for cost optimization                         │
└─────────────────────────────────────────────────────────────────────┘
```

## Key Concepts

### S3 Event Notifications
- Trigger functions on object creation, deletion, or restoration
- Filter by prefix/suffix (e.g., only `.json` or `.csv` files)
- Asynchronous invocation model
- Events contain object metadata (bucket, key, size, etag)

### Lambda Event-Driven Architecture
- Lambda automatically scales with S3 events
- Concurrent executions limited by account quota
- Retries on failure (up to 2 times for S3 events)
- Failed events can go to DLQ

### Dead Letter Queue (DLQ)
- Captures failed Lambda invocations after retries
- Can be SQS or SNS
- Enables debugging and recovery of failed events
- Essential for production serverless applications

### Lambda Concurrency
- **Unreserved concurrency**: Shared pool (default)
- **Reserved concurrency**: Guaranteed capacity for function
- **Provisioned concurrency**: Pre-warmed instances (eliminates cold starts)

### DynamoDB Integration
- Store processed file metadata
- Track processing status
- Query by timestamp, file type, etc.
- On-demand or provisioned capacity

## Prerequisites

- AWS Account with appropriate permissions
- AWS CLI configured
- Basic understanding of S3 and Lambda
- Familiarity with JSON and data processing

## Deployment Options

### Option 1: CloudFormation (Recommended for Beginners)

```bash
cd lab-17-lambda-s3-dynamodb

# Deploy using CloudFormation
aws cloudformation create-stack \
  --stack-name lab17-lambda-s3-dynamodb \
  --template-body file://cloudformation/template.yaml \
  --parameters ParameterKey=EnvironmentName,ParameterValue=Lab17 \
  --capabilities CAPABILITY_IAM \
  --region us-east-1

# Wait for completion
aws cloudformation wait stack-create-complete \
  --stack-name lab17-lambda-s3-dynamodb \
  --region us-east-1

# Get outputs
aws cloudformation describe-stacks \
  --stack-name lab17-lambda-s3-dynamodb \
  --query 'Stacks[0].Outputs' \
  --region us-east-1
```

### Option 2: Terraform

```bash
cd lab-17-lambda-s3-dynamodb/terraform

# Initialize Terraform
terraform init

# Review plan
terraform plan

# Apply configuration
terraform apply -auto-approve

# View outputs
terraform output
```

### Option 3: Automated Script

```bash
cd lab-17-lambda-s3-dynamodb
./scripts/deploy.sh
```

## Testing & Validation

```bash
# Run validation tests
./scripts/test.sh

# Expected validations:
# ✓ S3 buckets created
# ✓ S3 event notification configured
# ✓ Lambda function active
# ✓ DLQ configured
# ✓ DynamoDB table active
# ✓ Reserved concurrency set
# ✓ File upload triggers Lambda successfully
```

## Manual Testing Steps

1. **Upload a test file to S3**
   ```bash
   # Get bucket name from CloudFormation outputs
   UPLOAD_BUCKET=$(aws cloudformation describe-stacks \
     --stack-name lab17-lambda-s3-dynamodb \
     --query 'Stacks[0].Outputs[?OutputKey==`UploadBucketName`].OutputValue' \
     --output text)

   # Create a test JSON file
   echo '{"name":"test-file","type":"demo","data":[1,2,3]}' > test-file.json

   # Upload to S3
   aws s3 cp test-file.json s3://$UPLOAD_BUCKET/uploads/test-file.json

   # Wait a few seconds for Lambda to process
   sleep 5

   # Check DynamoDB for record
   TABLE_NAME=$(aws cloudformation describe-stacks \
     --stack-name lab17-lambda-s3-dynamodb \
     --query 'Stacks[0].Outputs[?OutputKey==`TableName`].OutputValue' \
     --output text)

   aws dynamodb scan --table-name $TABLE_NAME --max-items 5
   ```

2. **Test with multiple files (concurrency)**
   ```bash
   # Upload multiple files concurrently
   for i in {1..10}; do
     echo "{\"id\":$i,\"name\":\"file-$i\"}" > file-$i.json
     aws s3 cp file-$i.json s3://$UPLOAD_BUCKET/uploads/file-$i.json &
   done
   wait

   # Check Lambda concurrent executions
   aws cloudwatch get-metric-statistics \
     --namespace AWS/Lambda \
     --metric-name ConcurrentExecutions \
     --dimensions Name=FunctionName,Value=Lab17-ProcessUpload \
     --start-time $(date -u -d '5 minutes ago' +%Y-%m-%dT%H:%M:%S) \
     --end-time $(date -u +%Y-%m-%dT%H:%M:%S) \
     --period 60 \
     --statistics Maximum
   ```

3. **Test error handling (upload invalid file)**
   ```bash
   # Upload a file that will cause processing errors
   echo "This is not valid JSON" > invalid.json
   aws s3 cp invalid.json s3://$UPLOAD_BUCKET/uploads/invalid.json

   # Wait for processing
   sleep 10

   # Check DLQ for failed message
   DLQ_URL=$(aws cloudformation describe-stacks \
     --stack-name lab17-lambda-s3-dynamodb \
     --query 'Stacks[0].Outputs[?OutputKey==`DLQUrl`].OutputValue' \
     --output text)

   aws sqs receive-message --queue-url $DLQ_URL
   ```

4. **Check CloudWatch Logs**
   ```bash
   # View Lambda logs
   aws logs tail /aws/lambda/Lab17-ProcessUpload --follow

   # Get error count
   aws logs filter-log-events \
     --log-group-name /aws/lambda/Lab17-ProcessUpload \
     --filter-pattern "ERROR" \
     --start-time $(date -u -d '1 hour ago' +%s)000
   ```

5. **Verify concurrency settings**
   ```bash
   # Check reserved concurrency
   aws lambda get-function-concurrency \
     --function-name Lab17-ProcessUpload
   ```

## Use Cases

### 1. Image Processing Pipeline
```python
# Lambda function to resize/optimize images uploaded to S3
import json
from PIL import Image
import boto3
from io import BytesIO

def lambda_handler(event, context):
    s3 = boto3.client('s3')

    for record in event['Records']:
        bucket = record['s3']['bucket']['name']
        key = record['s3']['object']['key']

        # Get image
        response = s3.get_object(Bucket=bucket, Key=key)
        img = Image.open(BytesIO(response['Body'].read()))

        # Resize
        img.thumbnail((800, 800))

        # Save to processed bucket
        buffer = BytesIO()
        img.save(buffer, 'JPEG')
        buffer.seek(0)

        s3.put_object(
            Bucket='processed-bucket',
            Key=f'resized/{key}',
            Body=buffer
        )
```

### 2. Log Analysis
```python
# Process log files uploaded to S3
import json
import boto3
from datetime import datetime

def lambda_handler(event, context):
    s3 = boto3.client('s3')
    dynamodb = boto3.resource('dynamodb')
    table = dynamodb.Table('LogAnalysis')

    for record in event['Records']:
        bucket = record['s3']['bucket']['name']
        key = record['s3']['object']['key']

        # Read log file
        obj = s3.get_object(Bucket=bucket, Key=key)
        logs = obj['Body'].read().decode('utf-8')

        # Parse and count errors
        error_count = logs.count('ERROR')
        warning_count = logs.count('WARNING')

        # Store in DynamoDB
        table.put_item(Item={
            'logFile': key,
            'timestamp': datetime.now().isoformat(),
            'errorCount': error_count,
            'warningCount': warning_count,
            'fileSize': record['s3']['object']['size']
        })
```

### 3. Data ETL (Extract, Transform, Load)
```python
# Process CSV files and load into DynamoDB
import csv
import boto3
from io import StringIO

def lambda_handler(event, context):
    s3 = boto3.client('s3')
    dynamodb = boto3.resource('dynamodb')
    table = dynamodb.Table('ProcessedData')

    for record in event['Records']:
        bucket = record['s3']['bucket']['name']
        key = record['s3']['object']['key']

        # Read CSV
        obj = s3.get_object(Bucket=bucket, Key=key)
        data = obj['Body'].read().decode('utf-8')

        # Parse CSV
        reader = csv.DictReader(StringIO(data))

        # Batch write to DynamoDB
        with table.batch_writer() as batch:
            for row in reader:
                batch.put_item(Item=row)
```

## Cost Estimation

```bash
# Run cost calculator
python3 cost-calculator/estimate.py

# Expected monthly cost: ~$3-8 (light to medium usage)
# - S3 storage: $0.023 per GB
# - S3 requests: $0.0004 per 1,000 PUT requests
# - Lambda invocations: First 1M free
# - DynamoDB: Pay-per-request pricing
# - SQS (DLQ): First 1M requests free
```

## Best Practices

1. **Error Handling**
   - Always configure DLQ for S3-triggered functions
   - Implement proper try/catch blocks
   - Log errors with context (bucket, key, error message)

2. **Performance**
   - Use appropriate Lambda memory (affects CPU)
   - Consider provisioned concurrency for time-sensitive processing
   - Process files in batches when possible

3. **Cost Optimization**
   - Set S3 lifecycle policies to archive/delete old files
   - Use S3 Intelligent-Tiering for varying access patterns
   - Monitor and optimize Lambda execution time

4. **Security**
   - Use least-privilege IAM roles
   - Enable S3 bucket versioning
   - Encrypt data at rest (S3, DynamoDB)
   - Use VPC endpoints for private connectivity

## Cleanup

```bash
# Option 1: Automated cleanup
./scripts/cleanup.sh

# Option 2: CloudFormation
aws cloudformation delete-stack --stack-name lab17-lambda-s3-dynamodb

# Option 3: Terraform
cd terraform
terraform destroy -auto-approve
```

## Common Issues & Troubleshooting

### Issue: Lambda not triggered by S3 events
**Solution:** Check S3 event notification configuration and Lambda permissions

### Issue: Files not appearing in DynamoDB
**Solution:** Check Lambda logs for errors, verify table permissions

### Issue: Throttling errors
**Solution:** Increase reserved concurrency or switch to provisioned concurrency

### Issue: DLQ messages not appearing
**Solution:** Verify DLQ configuration and check Lambda retry attempts

## Key Takeaways for SAA-C03 Exam

1. **S3 Event Notifications:** Understand event types and filtering options
2. **Lambda Concurrency:** Know the difference between reserved and provisioned
3. **DLQ Implementation:** Required for production serverless applications
4. **Error Handling:** Understand retry behavior for different event sources
5. **Performance:** Memory affects both CPU and cost
6. **Monitoring:** CloudWatch Logs, Metrics, and X-Ray for distributed tracing
7. **Security:** IAM roles, encryption, and VPC integration

## Next Steps

- **Lab 18:** Step Functions for Workflow Orchestration
- **Lab 19:** EventBridge with Lambda and SNS Integration
- **Lab 20:** Complete Serverless Web Application

## Additional Resources

- [S3 Event Notifications](https://docs.aws.amazon.com/AmazonS3/latest/userguide/NotificationHowTo.html)
- [Lambda with S3](https://docs.aws.amazon.com/lambda/latest/dg/with-s3.html)
- [Lambda DLQ](https://docs.aws.amazon.com/lambda/latest/dg/invocation-async.html#invocation-dlq)
- [Lambda Concurrency](https://docs.aws.amazon.com/lambda/latest/dg/configuration-concurrency.html)

## Practice Questions

See `exam-questions/questions.md` for 10 SAA-C03 practice questions related to this lab.
