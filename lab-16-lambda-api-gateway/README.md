# Lab 16: Lambda Functions with API Gateway

**Difficulty:** Intermediate
**Estimated Time:** 60 minutes
**Cost:** ~$0.10/hour

## Objectives

By completing this lab, you will:

1. Create Lambda functions using Python and Node.js
2. Deploy a REST API using Amazon API Gateway
3. Implement CORS for cross-origin requests
4. Configure API authentication and authorization
5. Set up request throttling and rate limiting
6. Use Lambda layers for shared dependencies
7. Manage environment variables securely
8. Understand serverless API architecture patterns

## Architecture Diagram

```
┌────────────────────────────────────────────────────────────────────┐
│                         Internet/Client                            │
└────────────────────────┬───────────────────────────────────────────┘
                         │
                         │ HTTPS (TLS 1.2)
                         │
                         ▼
┌────────────────────────────────────────────────────────────────────┐
│                    API Gateway REST API                            │
│  ┌──────────────────────────────────────────────────────────────┐ │
│  │  /users (GET, POST)    - User management                     │ │
│  │  /users/{id} (GET, PUT, DELETE) - Single user operations     │ │
│  │  /products (GET, POST) - Product catalog                     │ │
│  │  /orders (POST)        - Order processing                    │ │
│  └──────────────────────────────────────────────────────────────┘ │
│                                                                    │
│  Features:                                                         │
│  • CORS enabled                                                    │
│  • API Key authentication                                          │
│  • Request throttling (10,000 req/sec, 5,000 burst)               │
│  • Request/Response validation                                     │
└────────────────┬───────────────┬───────────────┬───────────────────┘
                 │               │               │
                 ▼               ▼               ▼
        ┌────────────┐  ┌────────────┐  ┌────────────┐
        │  Lambda    │  │  Lambda    │  │  Lambda    │
        │  Function  │  │  Function  │  │  Function  │
        │  (Python)  │  │  (Node.js) │  │  (Python)  │
        │            │  │            │  │            │
        │  Get Users │  │  Create    │  │  Process   │
        │            │  │  User      │  │  Order     │
        └─────┬──────┘  └──────┬─────┘  └──────┬─────┘
              │                │                │
              │  ┌─────────────┴────────────┐   │
              │  │                          │   │
              │  │   Lambda Layer           │   │
              │  │   (Shared utilities,     │   │
              │  │    AWS SDK, etc.)        │   │
              │  │                          │   │
              │  └──────────────────────────┘   │
              │                                 │
              ▼                                 ▼
      ┌───────────────┐               ┌────────────────┐
      │   DynamoDB    │               │   SNS Topic    │
      │   Table       │               │   (Notif.)     │
      │   (Users)     │               │                │
      └───────────────┘               └────────────────┘
              │
              ▼
      ┌───────────────┐
      │   CloudWatch  │
      │   Logs        │
      └───────────────┘
```

## Key Concepts

### AWS Lambda
- Event-driven, serverless compute service
- Pay only for compute time consumed
- Automatic scaling and high availability
- Supports multiple programming languages

### API Gateway
- Fully managed API service
- RESTful and WebSocket APIs
- Built-in security features
- Request/response transformations
- Caching and throttling capabilities

### Lambda Layers
- Share code and dependencies across functions
- Reduce deployment package size
- Version management for shared libraries
- Maximum 5 layers per function

### Environment Variables
- Store configuration outside code
- Encryption at rest with KMS
- Different values per stage (dev, prod)

## Prerequisites

- AWS Account with appropriate permissions
- AWS CLI configured
- Python 3.9+ and Node.js 18+ installed
- Basic understanding of REST APIs
- Familiarity with Lambda concepts

## Deployment Options

### Option 1: CloudFormation (Recommended for Beginners)

```bash
cd lab-16-lambda-api-gateway

# Deploy using CloudFormation
aws cloudformation create-stack \
  --stack-name lab16-lambda-api-gateway \
  --template-body file://cloudformation/template.yaml \
  --parameters ParameterKey=EnvironmentName,ParameterValue=Lab16 \
  --capabilities CAPABILITY_IAM \
  --region us-east-1

# Wait for completion
aws cloudformation wait stack-create-complete \
  --stack-name lab16-lambda-api-gateway \
  --region us-east-1

# Get outputs (API endpoint URL)
aws cloudformation describe-stacks \
  --stack-name lab16-lambda-api-gateway \
  --query 'Stacks[0].Outputs' \
  --region us-east-1
```

### Option 2: Terraform

```bash
cd lab-16-lambda-api-gateway/terraform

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
cd lab-16-lambda-api-gateway
./scripts/deploy.sh
```

## Testing & Validation

```bash
# Run validation tests
./scripts/test.sh

# Expected validations:
# ✓ Lambda functions created and active
# ✓ API Gateway endpoint accessible
# ✓ CORS headers present in responses
# ✓ API key authentication working
# ✓ Throttling limits configured
# ✓ Lambda layers attached correctly
# ✓ Environment variables set
```

## Manual Testing Steps

1. **Test API Endpoint (Public - No Auth)**
   ```bash
   # Get the API endpoint from CloudFormation outputs
   API_URL=$(aws cloudformation describe-stacks \
     --stack-name lab16-lambda-api-gateway \
     --query 'Stacks[0].Outputs[?OutputKey==`ApiUrl`].OutputValue' \
     --output text)

   # Test GET /users endpoint
   curl -X GET "$API_URL/users"

   # Expected: 200 OK with user list
   ```

2. **Test with API Key**
   ```bash
   # Get API key
   API_KEY=$(aws apigateway get-api-keys \
     --query 'items[?name==`Lab16-API-Key`].id' \
     --output text)

   API_KEY_VALUE=$(aws apigateway get-api-key \
     --api-key $API_KEY \
     --include-value \
     --query 'value' \
     --output text)

   # Test with API key
   curl -X POST "$API_URL/users" \
     -H "x-api-key: $API_KEY_VALUE" \
     -H "Content-Type: application/json" \
     -d '{"name":"John Doe","email":"john@example.com"}'

   # Expected: 201 Created with user object
   ```

3. **Test CORS**
   ```bash
   # Test preflight request
   curl -X OPTIONS "$API_URL/users" \
     -H "Origin: https://example.com" \
     -H "Access-Control-Request-Method: POST" \
     -i

   # Expected: CORS headers in response
   # Access-Control-Allow-Origin: *
   # Access-Control-Allow-Methods: GET,POST,PUT,DELETE,OPTIONS
   ```

4. **Test Individual Lambda Functions**
   ```bash
   # Invoke Lambda directly
   aws lambda invoke \
     --function-name Lab16-GetUsers \
     --payload '{"httpMethod":"GET","path":"/users"}' \
     --region us-east-1 \
     response.json

   cat response.json
   ```

5. **Verify Lambda Layers**
   ```bash
   # Check attached layers
   aws lambda get-function-configuration \
     --function-name Lab16-GetUsers \
     --query 'Layers[*].Arn'
   ```

6. **Check CloudWatch Logs**
   ```bash
   # View recent logs
   aws logs tail /aws/lambda/Lab16-GetUsers --follow
   ```

## Load Testing

```bash
# Install Apache Bench or use curl in a loop
# Test throttling limits
for i in {1..100}; do
  curl -s -o /dev/null -w "%{http_code}\n" "$API_URL/users" &
done

# Expected: Some requests should return 429 (Too Many Requests)
```

## API Endpoints Reference

### GET /users
- **Description:** Retrieve all users
- **Authentication:** None
- **Response:** 200 OK with user array

### POST /users
- **Description:** Create a new user
- **Authentication:** API Key required
- **Request Body:** `{"name": "string", "email": "string"}`
- **Response:** 201 Created with user object

### GET /users/{id}
- **Description:** Retrieve a specific user
- **Authentication:** API Key required
- **Response:** 200 OK with user object

### PUT /users/{id}
- **Description:** Update a user
- **Authentication:** API Key required
- **Request Body:** `{"name": "string", "email": "string"}`
- **Response:** 200 OK with updated user

### DELETE /users/{id}
- **Description:** Delete a user
- **Authentication:** API Key required
- **Response:** 204 No Content

### GET /products
- **Description:** Retrieve all products
- **Authentication:** None
- **Response:** 200 OK with product array

### POST /orders
- **Description:** Create an order
- **Authentication:** API Key required
- **Request Body:** `{"userId": "string", "productId": "string", "quantity": number}`
- **Response:** 201 Created with order object

## Cost Estimation

```bash
# Run cost calculator
python3 cost-calculator/estimate.py

# Expected monthly cost: ~$5-10 (light usage)
# - Lambda requests: First 1M free, then $0.20 per 1M
# - Lambda duration: First 400,000 GB-seconds free
# - API Gateway: First 1M calls free, then $3.50 per 1M
# - DynamoDB: 25GB storage free, on-demand pricing
# - Data transfer: ~$1-2/month
```

## Performance Optimization

1. **Lambda Cold Start Reduction**
   - Use provisioned concurrency for critical functions
   - Minimize deployment package size
   - Use Lambda layers for dependencies

2. **API Gateway Caching**
   - Enable caching for GET requests
   - Set appropriate TTL (300-3600 seconds)

3. **DynamoDB Optimization**
   - Use on-demand capacity for variable workloads
   - Implement proper indexes for queries

## Security Best Practices

1. **API Key Rotation**
   ```bash
   # Create new API key
   aws apigateway create-api-key \
     --name Lab16-API-Key-New \
     --enabled
   ```

2. **Lambda Function Permissions**
   - Follow least privilege principle
   - Use IAM roles for Lambda execution
   - Enable VPC for private resources access

3. **Environment Variable Encryption**
   - Use KMS to encrypt sensitive data
   - Never store secrets in code

4. **API Gateway Security**
   - Enable WAF for DDoS protection
   - Implement request validation
   - Use resource policies for access control

## Cleanup

```bash
# Option 1: Automated cleanup
./scripts/cleanup.sh

# Option 2: CloudFormation
aws cloudformation delete-stack --stack-name lab16-lambda-api-gateway

# Option 3: Terraform
cd terraform
terraform destroy -auto-approve
```

## Common Issues & Troubleshooting

### Issue: 403 Forbidden from API Gateway
**Solution:** Check API key is included in request header (x-api-key)

### Issue: Lambda function timeout
**Solution:** Increase timeout in function configuration (max 15 minutes)

### Issue: CORS errors in browser
**Solution:** Verify OPTIONS method is configured with proper CORS headers

### Issue: High latency on cold starts
**Solution:** Implement provisioned concurrency or use smaller deployment packages

### Issue: 429 Too Many Requests
**Solution:** This is expected throttling behavior; adjust limits if needed

## Key Takeaways for SAA-C03 Exam

1. **Lambda Execution Model:** Understand cold starts, warm starts, and execution context reuse
2. **API Gateway Integration:** Know REST vs HTTP vs WebSocket APIs
3. **Authentication Methods:** API keys, Lambda authorizers, Cognito, IAM
4. **Throttling & Quotas:** Default limits and how to increase them
5. **Error Handling:** Retry behavior, DLQs, and error responses
6. **Cost Optimization:** Free tier, pricing model, and cost reduction strategies
7. **Monitoring:** CloudWatch Logs, Metrics, X-Ray for distributed tracing
8. **Security:** IAM roles, resource policies, encryption at rest/transit

## Next Steps

- **Lab 17:** Lambda with S3 Event Triggers and DynamoDB
- **Lab 18:** Step Functions for Workflow Orchestration
- **Lab 20:** Complete Serverless Web Application

## Additional Resources

- [AWS Lambda Documentation](https://docs.aws.amazon.com/lambda/)
- [API Gateway Developer Guide](https://docs.aws.amazon.com/apigateway/)
- [Lambda Best Practices](https://docs.aws.amazon.com/lambda/latest/dg/best-practices.html)
- [API Gateway Security](https://docs.aws.amazon.com/apigateway/latest/developerguide/security.html)
- [Lambda Layers](https://docs.aws.amazon.com/lambda/latest/dg/configuration-layers.html)

## Practice Questions

See `exam-questions/questions.md` for 10 SAA-C03 practice questions related to this lab.
