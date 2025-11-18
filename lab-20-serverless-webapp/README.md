# Lab 20: Complete Serverless Web Application

**Difficulty:** Advanced
**Estimated Time:** 120 minutes
**Cost:** ~$0.50/hour

## Objectives

By completing this lab, you will:

1. Build a complete serverless architecture
2. Implement API Gateway + Lambda + DynamoDB backend
3. Deploy static website on S3 with CloudFront CDN
4. Configure Cognito for user authentication
5. Implement CRUD operations for a task management app
6. Set up CI/CD pipeline (optional)
7. Monitor and debug the full stack
8. Optimize for cost and performance

## Architecture Diagram

```
┌────────────────────────────────────────────────────────────────────┐
│                          Users / Browsers                          │
└────────────┬───────────────────────────────────────────────────────┘
             │
             │ HTTPS
             ▼
┌─────────────────────────────────────────────────────────────────────┐
│                        CloudFront CDN                               │
│  (Global edge locations, SSL/TLS, caching)                          │
└────────┬────────────────────────────────────┬───────────────────────┘
         │                                    │
         │ /api/*                            │ /*
         │                                    │
         ▼                                    ▼
┌──────────────────────┐           ┌──────────────────────┐
│   API Gateway        │           │   S3 Bucket          │
│   REST API           │           │   (Static Website)   │
│                      │           │   - index.html       │
│   /tasks (CRUD)      │           │   - app.js           │
│   /users (profile)   │           │   - styles.css       │
└──────────┬───────────┘           └──────────────────────┘
           │
           │ Cognito Authorizer
           │
┌──────────▼───────────────────────────────────────────────┐
│                  AWS Cognito                             │
│   User Pool: Authentication & Authorization              │
│   - Sign up/Sign in                                      │
│   - JWT tokens                                           │
│   - MFA (optional)                                       │
└──────────────────────────────────────────────────────────┘
           │
           │ Authenticated requests
           │
┌──────────▼────────────────────────────────────────────────┐
│                Lambda Functions                           │
│                                                            │
│  ┌───────────┐  ┌───────────┐  ┌───────────┐            │
│  │ GetTasks  │  │CreateTask │  │UpdateTask │            │
│  └─────┬─────┘  └─────┬─────┘  └─────┬─────┘            │
│        │              │              │                    │
│  ┌─────▼──────┐  ┌───▼──────┐  ┌────▼──────┐            │
│  │DeleteTask  │  │GetUser   │  │UpdateUser │            │
│  └─────┬──────┘  └────┬─────┘  └────┬──────┘            │
└────────┼──────────────┼──────────────┼────────────────────┘
         │              │              │
         └──────────────┴──────────────┘
                        │
                        ▼
┌────────────────────────────────────────────────────────────┐
│                   DynamoDB Tables                          │
│                                                            │
│   ┌─────────────────┐       ┌──────────────────┐         │
│   │  Tasks Table    │       │   Users Table    │         │
│   │  PK: taskId     │       │   PK: userId     │         │
│   │  GSI: userId    │       │   Attributes:    │         │
│   │  Attributes:    │       │   - email        │         │
│   │  - title        │       │   - name         │         │
│   │  - description  │       │   - preferences  │         │
│   │  - status       │       └──────────────────┘         │
│   │  - createdAt    │                                     │
│   └─────────────────┘                                     │
└────────────────────────────────────────────────────────────┘
         │
         │ Streams
         ▼
┌────────────────────────────────────────────────────────────┐
│              CloudWatch / X-Ray                            │
│   - Logs aggregation                                       │
│   - Metrics and alarms                                     │
│   - Distributed tracing                                    │
│   - Performance insights                                   │
└────────────────────────────────────────────────────────────┘
```

## Application Features

### Task Management App
- **Create tasks:** Add new tasks with title, description, due date
- **List tasks:** View all tasks with filtering and sorting
- **Update tasks:** Edit task details and mark as complete
- **Delete tasks:** Remove tasks
- **User profile:** Manage user preferences

### Frontend (Static Website)
- Responsive single-page application (SPA)
- JavaScript with Cognito SDK for authentication
- REST API calls to backend
- Real-time updates

### Backend (Serverless)
- RESTful API with API Gateway
- Lambda functions for business logic
- DynamoDB for data persistence
- Cognito for authentication
- CloudWatch for monitoring

## Prerequisites

- Completed Labs 16-19
- Basic HTML/JavaScript knowledge
- Understanding of REST APIs
- AWS account with appropriate permissions

## Deployment Options

### Option 1: CloudFormation (Complete Stack)
```bash
cd lab-20-serverless-webapp
./scripts/deploy.sh

# This deploys:
# - S3 bucket for website
# - CloudFront distribution
# - Cognito User Pool
# - API Gateway
# - Lambda functions (6)
# - DynamoDB tables (2)
# - IAM roles and policies
```

### Option 2: Terraform
```bash
cd lab-20-serverless-webapp/terraform
terraform init
terraform apply -auto-approve
```

### Option 3: Manual Step-by-Step
See detailed instructions in README sections below.

## Testing the Application

```bash
./scripts/test.sh

# Manual testing:
# 1. Open CloudFront URL in browser
# 2. Sign up for new account
# 3. Verify email (check spam folder)
# 4. Sign in with credentials
# 5. Create, update, delete tasks
# 6. Check CloudWatch logs for Lambda invocations
```

## API Endpoints

### Authentication
- `POST /signup` - Create new user account
- `POST /signin` - Authenticate user
- `POST /signout` - End user session
- `POST /refresh` - Refresh access token

### Tasks
- `GET /tasks` - List all tasks for authenticated user
- `GET /tasks/{taskId}` - Get specific task
- `POST /tasks` - Create new task
- `PUT /tasks/{taskId}` - Update task
- `DELETE /tasks/{taskId}` - Delete task

### Users
- `GET /users/me` - Get current user profile
- `PUT /users/me` - Update user profile

## Frontend Code Structure

```
website/
├── index.html          # Main application page
├── css/
│   └── styles.css      # Application styles
├── js/
│   ├── app.js          # Main application logic
│   ├── auth.js         # Cognito authentication
│   ├── api.js          # API Gateway calls
│   └── config.js       # Configuration (API URL, Cognito IDs)
└── assets/
    ├── logo.png
    └── favicon.ico
```

## Backend Lambda Functions

### GetTasks Function
```python
import json
import boto3
import os
from boto3.dynamodb.conditions import Key

dynamodb = boto3.resource('dynamodb')
table = dynamodb.Table(os.environ['TASKS_TABLE'])

def lambda_handler(event, context):
    user_id = event['requestContext']['authorizer']['claims']['sub']

    response = table.query(
        IndexName='UserIdIndex',
        KeyConditionExpression=Key('userId').eq(user_id)
    )

    return {
        'statusCode': 200,
        'headers': {'Access-Control-Allow-Origin': '*'},
        'body': json.dumps(response['Items'])
    }
```

### CreateTask Function
```python
import json
import boto3
import os
import uuid
from datetime import datetime

dynamodb = boto3.resource('dynamodb')
table = dynamodb.Table(os.environ['TASKS_TABLE'])

def lambda_handler(event, context):
    user_id = event['requestContext']['authorizer']['claims']['sub']
    body = json.loads(event['body'])

    task = {
        'taskId': str(uuid.uuid4()),
        'userId': user_id,
        'title': body['title'],
        'description': body.get('description', ''),
        'status': 'pending',
        'createdAt': datetime.utcnow().isoformat(),
        'updatedAt': datetime.utcnow().isoformat()
    }

    table.put_item(Item=task)

    return {
        'statusCode': 201,
        'headers': {'Access-Control-Allow-Origin': '*'},
        'body': json.dumps(task)
    }
```

## Cost Estimation

```bash
python3 cost-calculator/estimate.py

# Expected monthly cost (light usage):
# - CloudFront: $1-5
# - API Gateway: $3.50 per 1M requests (first 1M free)
# - Lambda: First 1M requests free
# - DynamoDB: $1-3 (on-demand)
# - Cognito: First 50K MAU free
# - S3: $0.023 per GB
# - Total: ~$5-15/month for light usage
```

## Performance Optimization

1. **CloudFront Caching**
   - Cache static assets (CSS, JS, images)
   - Set appropriate TTL values
   - Use cache invalidation for updates

2. **API Gateway**
   - Enable caching for GET requests
   - Set throttling limits
   - Use request/response compression

3. **Lambda**
   - Optimize memory allocation
   - Reduce cold starts with provisioned concurrency
   - Use Lambda layers for shared dependencies

4. **DynamoDB**
   - Use on-demand for variable workloads
   - Implement proper indexes (GSI)
   - Enable DynamoDB Streams for async processing

## Security Best Practices

1. **Authentication**: Cognito User Pools with MFA
2. **Authorization**: API Gateway Cognito authorizer
3. **Encryption**: TLS/SSL via CloudFront, S3/DynamoDB encryption at rest
4. **IAM**: Least privilege policies
5. **Secrets**: Store in Secrets Manager, not environment variables
6. **CORS**: Properly configured for your domain
7. **WAF**: Optional - protect against common attacks

## Monitoring and Debugging

1. **CloudWatch Logs**: Lambda execution logs
2. **CloudWatch Metrics**: API Gateway requests, Lambda duration
3. **X-Ray**: Distributed tracing across services
4. **CloudWatch Alarms**: Alert on errors, high latency
5. **CloudWatch Dashboards**: Centralized monitoring

## Cleanup

```bash
./scripts/cleanup.sh

# This removes:
# - CloudFormation stack
# - S3 bucket contents
# - CloudFront distribution (takes ~15 min)
# - All Lambda functions
# - DynamoDB tables
# - Cognito User Pool
```

## Common Issues & Troubleshooting

### Issue: CORS errors in browser
**Solution:** Verify API Gateway CORS configuration and Lambda response headers

### Issue: 401 Unauthorized
**Solution:** Check Cognito token is included in Authorization header

### Issue: CloudFront not serving latest files
**Solution:** Create cache invalidation or use versioned filenames

### Issue: Lambda timeout
**Solution:** Increase timeout, optimize code, check DynamoDB performance

## Key Takeaways for SAA-C03 Exam

1. **Serverless Architecture**: Benefits, use cases, limitations
2. **API Gateway**: Integration types, authorizers, caching, throttling
3. **Cognito**: User Pools vs Identity Pools
4. **CloudFront**: CDN, edge locations, SSL/TLS, caching strategies
5. **DynamoDB**: Partition keys, GSI, streams, capacity modes
6. **Lambda**: Concurrency, layers, environment variables, VPC
7. **S3**: Static website hosting, bucket policies, CORS
8. **Monitoring**: CloudWatch Logs, Metrics, X-Ray tracing
9. **Cost Optimization**: Free tiers, on-demand vs provisioned

## Next Steps

- Implement CI/CD with CodePipeline
- Add more features (search, tags, sharing)
- Implement WebSocket for real-time updates
- Add image upload with S3
- Implement caching with ElastiCache
- Add analytics with Kinesis

## Additional Resources

- [AWS Serverless Application Model (SAM)](https://aws.amazon.com/serverless/sam/)
- [Serverless Framework](https://www.serverless.com/)
- [AWS Amplify](https://aws.amazon.com/amplify/)
- [Well-Architected Serverless Lens](https://docs.aws.amazon.com/wellarchitected/latest/serverless-applications-lens/)

## Practice Questions

See `exam-questions/questions.md` for 10 SAA-C03 practice questions related to this lab.
