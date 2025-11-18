# Lab 17: Lambda with S3 Event Triggers and DynamoDB - Practice Questions

## SAA-C03 Exam Practice Questions

### Question 1
An application processes files uploaded to S3 using Lambda. During peak hours, Lambda functions are throttled. What is the BEST solution?

A) Increase Lambda timeout
B) Configure reserved concurrency for the Lambda function
C) Use provisioned concurrency
D) Add more memory to Lambda

**Correct Answer: B**

**Explanation:** Reserved concurrency ensures dedicated capacity for the function, preventing throttling. Provisioned concurrency (C) is more expensive and unnecessary if cold starts aren't the issue. Timeout (A) and memory (D) don't affect concurrency limits.

---

### Question 2
A Lambda function occasionally fails to process S3 events. How should failed events be handled?

A) Increase retry attempts in Lambda
B) Configure a Dead Letter Queue (DLQ) for the Lambda function
C) Enable S3 versioning
D) Use Step Functions

**Correct Answer: B**

**Explanation:** DLQs capture failed invocations after retry attempts, enabling debugging and recovery. For S3 events, Lambda retries twice automatically, and DLQ captures events that still fail.

---

### Question 3
A company needs to process large files (>100MB) uploaded to S3. Lambda has a 15-minute timeout. What's the solution?

A) Increase Lambda timeout beyond 15 minutes
B) Split processing into multiple Lambda functions using Step Functions
C) Use EC2 instead of Lambda
D) Process files synchronously

**Correct Answer: B**

**Explanation:** Lambda has a hard 15-minute timeout limit. For longer processing, use Step Functions to orchestrate multiple Lambda functions or consider EC2/ECS for very long-running tasks.

---

### Question 4
What is the correct way to configure S3 to trigger Lambda on file upload?

A) Configure S3 event notification for ObjectCreated events
B) Use CloudWatch Events to poll S3
C) Enable S3 Transfer Acceleration
D) Use SNS between S3 and Lambda

**Correct Answer: A**

**Explanation:** S3 event notifications directly trigger Lambda for ObjectCreated, ObjectRemoved, and other events. This is the native and most efficient approach.

---

### Question 5
A Lambda function processes 1 million S3 events per day. How can costs be optimized?

A) Use larger Lambda memory allocation
B) Reduce Lambda timeout and optimize code execution time
C) Switch to EC2
D) Disable CloudWatch Logs

**Correct Answer: B**

**Explanation:** Lambda costs are based on execution time and memory. Reducing execution time directly reduces costs. The first 1M requests are free, so request count isn't the issue.

---

### Question 6
An S3-triggered Lambda function needs to access resources in a private VPC. What configuration is required?

A) Place Lambda in the VPC with proper security groups and subnets
B) Use VPC peering
C) Enable S3 VPC endpoint
D) No special configuration needed

**Correct Answer: A**

**Explanation:** Lambda functions can be configured to run in a VPC, allowing access to private resources. However, this adds cold start latency and requires NAT Gateway/VPC endpoints for internet access.

---

### Question 7
Files are uploaded to S3 with the same key, triggering Lambda multiple times. How to handle this?

A) Enable S3 versioning and process all versions
B) Use S3 object lock
C) Implement idempotency in Lambda using a unique request ID
D) Disable duplicate event notifications

**Correct Answer: C**

**Explanation:** Idempotency ensures the same event can be processed multiple times without adverse effects. Use a combination of S3 etag and bucket+key as unique identifiers in DynamoDB.

---

### Question 8
What is the maximum number of concurrent Lambda executions by default?

A) 100
B) 500
C) 1,000
D) 10,000

**Correct Answer: C**

**Explanation:** The default account-level concurrent execution limit is 1,000. This can be increased by requesting a limit increase from AWS Support.

---

### Question 9
A Lambda function processes S3 events but occasionally receives corrupt files. How to prevent processing corrupt data?

A) Validate file integrity in Lambda and use DLQ for corrupt files
B) Enable S3 integrity checks
C) Use S3 Object Lock
D) Increase Lambda timeout

**Correct Answer: A**

**Explanation:** Implement validation logic in Lambda (check file format, size, checksums). Send corrupt files to DLQ for investigation and alert via SNS.

---

### Question 10
Which S3 event types can trigger Lambda?

A) Only ObjectCreated
B) ObjectCreated, ObjectRemoved, ObjectRestore
C) Only ObjectCreated and ObjectRemoved
D) All S3 API calls

**Correct Answer: B**

**Explanation:** S3 supports ObjectCreated:*, ObjectRemoved:*, ObjectRestore:*, and ReducedRedundancyLostObject event types for triggering Lambda.

---

## Answer Key
1. B  2. B  3. B  4. A  5. B  6. A  7. C  8. C  9. A  10. B

## Resources
- [Using Lambda with S3](https://docs.aws.amazon.com/lambda/latest/dg/with-s3.html)
- [Lambda Concurrency](https://docs.aws.amazon.com/lambda/latest/dg/configuration-concurrency.html)
- [S3 Event Notifications](https://docs.aws.amazon.com/AmazonS3/latest/userguide/NotificationHowTo.html)
