# Lab 16: Lambda Functions with API Gateway - Practice Questions

## SAA-C03 Exam Practice Questions

### Question 1
A company is building a serverless REST API using API Gateway and Lambda. They need to ensure that only authenticated users can create and modify resources, while allowing public read access. Which approach provides the MOST cost-effective solution?

A) Use API Gateway API keys for all endpoints and distribute keys to users
B) Implement AWS Lambda authorizers for all endpoints
C) Use Amazon Cognito User Pools with API Gateway for write operations, and no authentication for read operations
D) Use IAM authentication for all API Gateway endpoints

**Correct Answer: C**

**Explanation:**
- **C is correct**: Using Cognito for authentication on write operations (POST, PUT, DELETE) while leaving read operations (GET) public is the most cost-effective and flexible solution. Cognito handles user management efficiently, and public read access requires no authentication overhead.
- **A is incorrect**: API keys are for usage tracking and throttling, not authentication. They can be easily compromised if distributed.
- **B is incorrect**: While Lambda authorizers work, using them for all endpoints is more expensive than using Cognito for only write operations.
- **D is incorrect**: IAM authentication requires AWS credentials for all users, which is not practical for public read access and is more complex to manage.

**AWS Documentation:**
- [API Gateway Authentication](https://docs.aws.amazon.com/apigateway/latest/developerguide/apigateway-control-access-to-api.html)
- [Amazon Cognito User Pools](https://docs.aws.amazon.com/cognito/latest/developerguide/cognito-user-identity-pools.html)

---

### Question 2
An application uses Lambda functions behind API Gateway. During peak hours, users experience increased latency and cold start issues. The company wants to minimize latency for the most frequently accessed endpoints. What solution should be implemented?

A) Increase Lambda function memory allocation
B) Enable API Gateway caching and use provisioned concurrency for critical Lambda functions
C) Switch from REST API to HTTP API in API Gateway
D) Increase Lambda timeout values

**Correct Answer: B**

**Explanation:**
- **B is correct**: API Gateway caching reduces Lambda invocations for repeated requests, and provisioned concurrency keeps Lambda functions warm, eliminating cold starts for critical functions.
- **A is incorrect**: While increasing memory can improve performance, it doesn't address cold starts or reduce redundant invocations.
- **C is incorrect**: HTTP APIs have lower latency, but switching doesn't solve the cold start problem or reduce unnecessary Lambda invocations.
- **D is incorrect**: Timeout values don't affect cold starts or latency; they only determine how long a function can run.

**AWS Documentation:**
- [API Gateway Caching](https://docs.aws.amazon.com/apigateway/latest/developerguide/api-gateway-caching.html)
- [Lambda Provisioned Concurrency](https://docs.aws.amazon.com/lambda/latest/dg/provisioned-concurrency.html)

---

### Question 3
A Lambda function processes API requests and writes data to DynamoDB. The function occasionally fails due to DynamoDB throttling during high traffic periods. What is the MOST appropriate solution?

A) Increase Lambda timeout to allow retries
B) Enable DynamoDB auto-scaling or switch to on-demand billing mode
C) Increase Lambda concurrency limits
D) Add an SQS queue between API Gateway and Lambda

**Correct Answer: B**

**Explanation:**
- **B is correct**: DynamoDB throttling occurs when write capacity is exceeded. Auto-scaling adjusts capacity based on demand, or on-demand mode automatically handles variable workloads without throttling.
- **A is incorrect**: Increasing timeout doesn't address the root cause (DynamoDB capacity) and may cause Lambda to retry throttled requests, making the problem worse.
- **C is incorrect**: Lambda concurrency isn't the bottleneck; DynamoDB write capacity is the issue.
- **D is incorrect**: Adding SQS changes the architecture from synchronous to asynchronous, which may not be acceptable for API requests requiring immediate responses.

**AWS Documentation:**
- [DynamoDB On-Demand Mode](https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/HowItWorks.ReadWriteCapacityMode.html)
- [DynamoDB Auto Scaling](https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/AutoScaling.html)

---

### Question 4
A company needs to share common utility libraries and dependencies across multiple Lambda functions to reduce deployment package sizes. What is the BEST approach?

A) Package all dependencies in each Lambda function
B) Use Lambda layers to share common dependencies
C) Store dependencies in S3 and download them at runtime
D) Use EFS mounted to all Lambda functions

**Correct Answer: B**

**Explanation:**
- **B is correct**: Lambda layers are specifically designed for sharing code and dependencies across multiple functions. They reduce deployment package size, simplify updates, and can be versioned independently.
- **A is incorrect**: Duplicating dependencies in each function increases deployment package size, deployment time, and maintenance overhead.
- **C is incorrect**: Downloading dependencies at runtime increases cold start time and requires additional code to manage downloads.
- **D is incorrect**: While EFS can be mounted to Lambda, it's overkill for sharing libraries, adds cost, and introduces latency. It's better suited for large files or data that needs to be shared and modified.

**AWS Documentation:**
- [Lambda Layers](https://docs.aws.amazon.com/lambda/latest/dg/configuration-layers.html)

---

### Question 5
An API Gateway REST API needs to handle 50,000 requests per second during peak hours. What configuration is required to support this load?

A) Default API Gateway settings can handle this load
B) Request a limit increase for the account-level throttle limit
C) Use multiple API Gateway endpoints with Route 53 for load balancing
D) Switch to AWS AppSync instead of API Gateway

**Correct Answer: B**

**Explanation:**
- **B is correct**: The default account-level throttle limit for API Gateway is 10,000 requests per second with bursts up to 5,000. To handle 50,000 RPS, you need to request a limit increase from AWS Support.
- **A is incorrect**: Default limits (10,000 RPS) are insufficient for 50,000 RPS.
- **C is incorrect**: The throttle limit is account-level, not per API endpoint. Creating multiple endpoints doesn't increase the overall limit.
- **D is incorrect**: AppSync is for GraphQL APIs, not REST APIs, and also has its own limits.

**AWS Documentation:**
- [API Gateway Quotas](https://docs.aws.amazon.com/apigateway/latest/developerguide/limits.html)
- [Throttle API Requests](https://docs.aws.amazon.com/apigateway/latest/developerguide/api-gateway-request-throttling.html)

---

### Question 6
A Lambda function behind API Gateway needs to access secrets like database passwords. What is the MOST secure way to manage these secrets?

A) Store secrets in Lambda environment variables with KMS encryption
B) Store secrets in AWS Secrets Manager and retrieve them in Lambda code
C) Pass secrets as parameters through API Gateway
D) Store secrets in an S3 bucket with encryption

**Correct Answer: B**

**Explanation:**
- **B is correct**: AWS Secrets Manager is purpose-built for managing secrets. It provides automatic rotation, encryption at rest, fine-grained access control, and audit logging. Lambda can retrieve secrets at runtime.
- **A is incorrect**: While environment variables can be encrypted with KMS, they're visible in the Lambda console to anyone with access. Secrets Manager is more secure and supports automatic rotation.
- **C is incorrect**: Passing secrets through API Gateway exposes them in logs and to potential API consumers. This is highly insecure.
- **D is incorrect**: S3 is for object storage, not secret management. It doesn't provide secret rotation or the same level of access control as Secrets Manager.

**AWS Documentation:**
- [AWS Secrets Manager](https://docs.aws.amazon.com/secretsmanager/latest/userguide/intro.html)
- [Using Secrets Manager with Lambda](https://docs.aws.amazon.com/secretsmanager/latest/userguide/retrieving-secrets_lambda.html)

---

### Question 7
An API needs to support CORS (Cross-Origin Resource Sharing) to allow web applications from different domains to access it. How should CORS be configured in API Gateway?

A) Enable CORS in Lambda function responses only
B) Configure CORS in API Gateway by adding OPTIONS methods and appropriate headers
C) Use CloudFront in front of API Gateway to handle CORS
D) CORS is automatically enabled in API Gateway; no configuration needed

**Correct Answer: B**

**Explanation:**
- **B is correct**: CORS requires configuring OPTIONS methods for preflight requests and adding appropriate headers (Access-Control-Allow-Origin, Access-Control-Allow-Methods, etc.) in API Gateway. Both OPTIONS responses and actual endpoint responses need CORS headers.
- **A is incorrect**: While Lambda responses need CORS headers, the OPTIONS preflight requests must be configured in API Gateway (often as MOCK integrations).
- **C is incorrect**: CloudFront can add CORS headers, but this is an additional complexity when API Gateway can handle it directly.
- **D is incorrect**: CORS is not automatically enabled; it must be explicitly configured.

**AWS Documentation:**
- [Enable CORS for API Gateway](https://docs.aws.amazon.com/apigateway/latest/developerguide/how-to-cors.html)

---

### Question 8
A company wants to monitor API Gateway and Lambda performance, including error rates, latency, and invocation counts. What is the MOST comprehensive monitoring solution?

A) Use CloudWatch Logs only
B) Enable CloudWatch detailed metrics and X-Ray tracing for both API Gateway and Lambda
C) Use third-party monitoring tools
D) Enable VPC Flow Logs

**Correct Answer: B**

**Explanation:**
- **B is correct**: CloudWatch provides metrics for both API Gateway (request count, latency, 4XX/5XX errors) and Lambda (invocations, errors, duration). X-Ray adds distributed tracing, allowing you to trace requests through API Gateway to Lambda and downstream services, identifying bottlenecks.
- **A is incorrect**: CloudWatch Logs capture execution logs but don't provide metrics visualization or distributed tracing.
- **C is incorrect**: While third-party tools can work, AWS native services (CloudWatch and X-Ray) provide comprehensive monitoring without additional cost or complexity.
- **D is incorrect**: VPC Flow Logs are for network traffic analysis, not application performance monitoring.

**AWS Documentation:**
- [Monitoring REST APIs with CloudWatch](https://docs.aws.amazon.com/apigateway/latest/developerguide/monitoring-cloudwatch.html)
- [AWS X-Ray](https://docs.aws.amazon.com/xray/latest/devguide/aws-xray.html)

---

### Question 9
A Lambda function needs different configuration values for development, staging, and production environments. What is the BEST practice for managing these configurations?

A) Hard-code values in Lambda function code with conditional logic
B) Use Lambda environment variables with different values per function version or alias
C) Store configurations in an S3 bucket
D) Pass configurations as API Gateway request parameters

**Correct Answer: B**

**Explanation:**
- **B is correct**: Lambda environment variables are the standard way to externalize configuration. Using Lambda aliases (dev, staging, prod) pointing to different versions, each with appropriate environment variables, is the best practice for managing multi-environment configurations.
- **A is incorrect**: Hard-coding values makes code less maintainable and requires redeployment for configuration changes.
- **C is incorrect**: While S3 can store configurations, it adds latency (reading from S3 on each invocation or during initialization) and complexity compared to environment variables.
- **D is incorrect**: API Gateway parameters are for runtime request data, not environment configuration. This would expose configuration and require changes at the API level.

**AWS Documentation:**
- [Lambda Environment Variables](https://docs.aws.amazon.com/lambda/latest/dg/configuration-envvars.html)
- [Lambda Aliases](https://docs.aws.amazon.com/lambda/latest/dg/configuration-aliases.html)

---

### Question 10
A serverless application processes credit card transactions via API Gateway and Lambda. The company must ensure PCI-DSS compliance and secure transmission of payment data. What security measures should be implemented?

A) Use API Gateway with HTTP endpoints and encrypt data in Lambda
B) Use API Gateway with HTTPS endpoints, AWS WAF, and encrypt sensitive data at rest using KMS
C) Store credit card data in DynamoDB with default encryption
D) Use Lambda environment variables to store encryption keys

**Correct Answer: B**

**Explanation:**
- **B is correct**: HTTPS ensures encrypted data in transit (required for PCI-DSS). AWS WAF protects against common web exploits (SQL injection, XSS). KMS encryption for sensitive data at rest (in DynamoDB, etc.) meets PCI-DSS requirements. Additional measures like request validation, logging, and access control should also be implemented.
- **A is incorrect**: HTTP (not HTTPS) transmits data in plain text, violating PCI-DSS requirements for encrypted transmission.
- **C is incorrect**: While DynamoDB encryption at rest is important, this answer doesn't address encryption in transit, which is critical for PCI-DSS.
- **D is incorrect**: Lambda environment variables (even encrypted) should not store sensitive data like credit card information. Use Secrets Manager or Parameter Store for secrets. Also, storing credit card data should be avoided when possible; use tokenization services.

**AWS Documentation:**
- [PCI-DSS Compliance on AWS](https://aws.amazon.com/compliance/pci-dss-level-1-faqs/)
- [AWS WAF](https://docs.aws.amazon.com/waf/latest/developerguide/waf-chapter.html)
- [Encryption with KMS](https://docs.aws.amazon.com/kms/latest/developerguide/overview.html)

---

## Answer Key
1. C
2. B
3. B
4. B
5. B
6. B
7. B
8. B
9. B
10. B

## Scoring Guide
- 9-10 correct: Excellent understanding of Lambda and API Gateway
- 7-8 correct: Good understanding, review missed topics
- 5-6 correct: Fair understanding, more study needed
- Below 5: Review Lambda and API Gateway documentation

## Additional Study Resources
- [AWS Lambda Developer Guide](https://docs.aws.amazon.com/lambda/latest/dg/)
- [API Gateway Developer Guide](https://docs.aws.amazon.com/apigateway/latest/developerguide/)
- [Serverless Application Lens](https://docs.aws.amazon.com/wellarchitected/latest/serverless-applications-lens/)
- [Lambda Best Practices](https://docs.aws.amazon.com/lambda/latest/dg/best-practices.html)
