# Lab 20: Complete Serverless Web Application - Practice Questions

## SAA-C03 Exam Practice Questions

### Question 1
A serverless web application uses CloudFront, API Gateway, Lambda, and DynamoDB. Users report slow initial load times. What should be optimized FIRST?

**A)** Increase Lambda memory
**B)** Enable CloudFront caching for static assets
**C)** Switch to provisioned DynamoDB
**D)** Add more API Gateway endpoints

**Answer: B** - CloudFront caching dramatically reduces load times for static assets (HTML, CSS, JS, images) by serving from edge locations.

---

### Question 2
Which Cognito feature is used for user authentication in a serverless web app?

**A)** Identity Pools
**B)** User Pools
**C)** Cognito Sync
**D)** Federated Identities

**Answer: B** - User Pools handle user registration, authentication, and account recovery. Identity Pools provide AWS credentials for accessing resources.

---

### Question 3
How should CORS be configured for a serverless API?

**A)** CloudFront only
**B)** API Gateway OPTIONS method + Lambda response headers
**C)** S3 bucket policy
**D)** No configuration needed

**Answer: B** - CORS requires OPTIONS preflight method in API Gateway and proper headers in Lambda responses (Access-Control-Allow-Origin, etc.)

---

### Question 4
What is the MOST cost-effective DynamoDB capacity mode for variable, unpredictable workloads?

**A)** Provisioned capacity
**B)** Reserved capacity
**C)** On-demand capacity
**D)** Auto-scaling

**Answer: C** - On-demand automatically scales with traffic and is cost-effective for unpredictable workloads (pay per request).

---

### Question 5
How can Lambda cold starts be minimized in a serverless web app?

**A)** Increase memory
**B)** Use provisioned concurrency
**C)** Add more functions
**D)** Increase timeout

**Answer: B** - Provisioned concurrency keeps Lambda instances warm, eliminating cold starts for critical functions.

---

### Question 6
What is the maximum API Gateway timeout for Lambda proxy integration?

**A)** 5 seconds
**B)** 15 seconds
**C)** 29 seconds
**D)** 5 minutes

**Answer: C** - API Gateway has a maximum integration timeout of 29 seconds.

---

### Question 7
How should secrets (database passwords) be managed in Lambda functions?

**A)** Environment variables
**B)** AWS Secrets Manager with runtime retrieval
**C)** Hardcode in function
**D)** S3 bucket

**Answer: B** - Secrets Manager provides secure storage, automatic rotation, and fine-grained access control. Lambda retrieves secrets at runtime.

---

### Question 8
Which service provides distributed tracing for serverless applications?

**A)** CloudWatch Logs
**B)** CloudWatch Metrics
**C)** AWS X-Ray
**D)** VPC Flow Logs

**Answer: C** - X-Ray provides end-to-end tracing across API Gateway, Lambda, DynamoDB, and other services.

---

### Question 9
How can you implement a read-heavy caching layer for DynamoDB?

**A)** Use DynamoDB Accelerator (DAX)
**B)** Use S3
**C)** Use Lambda@Edge
**D)** Use ElastiCache

**Answer: A** - DAX is an in-memory cache specifically designed for DynamoDB, providing microsecond response times.

---

### Question 10
What is the BEST way to deploy updates to a serverless web application?

**A)** Manual updates via console
**B)** CI/CD pipeline with CloudFormation/SAM
**C)** Direct Lambda code updates
**D)** S3 sync for all components

**Answer: B** - CI/CD with Infrastructure as Code (CloudFormation/SAM/CDK) enables automated, consistent, versioned deployments.

---

## Answer Key
1. B  2. B  3. B  4. C  5. B  6. C  7. B  8. C  9. A  10. B

## Scoring Guide
- 9-10: Excellent - Ready for serverless architectures
- 7-8: Good - Review missed concepts
- 5-6: Fair - More study needed
- <5: Review all serverless services documentation

## Additional Resources
- [Serverless on AWS](https://aws.amazon.com/serverless/)
- [Well-Architected Serverless Lens](https://docs.aws.amazon.com/wellarchitected/latest/serverless-applications-lens/)
- [AWS SAM](https://aws.amazon.com/serverless/sam/)
- [Serverless Patterns](https://serverlessland.com/patterns)
