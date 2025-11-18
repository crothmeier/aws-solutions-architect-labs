# Lab 09: EKS Cluster Deployment and Management

**Difficulty:** Advanced
**Estimated Time:** 120 minutes
**Cost:** ~$2.50/hour

## Objectives

By completing this lab, you will:

1. Deploy an Amazon EKS cluster with managed node groups
2. Configure kubectl to interact with EKS
3. Deploy Kubernetes applications (pods, deployments, services)
4. Configure Kubernetes Ingress with AWS Load Balancer Controller
5. Implement horizontal pod autoscaling (HPA)
6. Use Kubernetes ConfigMaps and Secrets
7. Monitor cluster with CloudWatch Container Insights
8. Understand EKS cost optimization strategies

## Architecture Diagram

```
                          Internet
                             │
                             ▼
                   ┌─────────────────┐
                   │  Application    │
                   │  Load Balancer  │
                   │  (ALB Ingress)  │
                   └────────┬────────┘
                            │
┌───────────────────────────┴────────────────────────────────┐
│                  VPC (10.0.0.0/16)                         │
│                                                            │
│    ┌────────────────────────────────────────────┐         │
│    │         EKS Cluster (Kubernetes)           │         │
│    │                                            │         │
│    │  ┌──────────────────────────────────────┐  │         │
│    │  │    EKS Control Plane (Managed)       │  │         │
│    │  │    - API Server                      │  │         │
│    │  │    - etcd                            │  │         │
│    │  │    - Scheduler                       │  │         │
│    │  └──────────────────────────────────────┘  │         │
│    │                                            │         │
│    │  ┌──────────────────────────────────────┐  │         │
│    │  │      Managed Node Group              │  │         │
│    │  │      Min: 2, Max: 6, Desired: 2      │  │         │
│    │  │                                      │  │         │
│    │  │  ┌────────┐    ┌────────┐          │  │         │
│    │  │  │ Pod    │    │ Pod    │          │  │         │
│    │  │  │        │    │        │          │  │         │
│    │  │  │ [App]  │    │ [App]  │          │  │         │
│    │  │  └────────┘    └────────┘          │  │         │
│    │  │                                      │  │         │
│    │  │  EC2 Worker Node  EC2 Worker Node    │  │         │
│    │  │  AZ us-east-1a   AZ us-east-1b      │  │         │
│    │  │  Private Subnet  Private Subnet      │  │         │
│    │  └──────────────────────────────────────┘  │         │
│    └────────────────────────────────────────────┘         │
│                                                            │
│    ┌──────────────────────────────────────────┐           │
│    │    Add-ons:                              │           │
│    │    - VPC CNI (Networking)                │           │
│    │    - CoreDNS                             │           │
│    │    - kube-proxy                          │           │
│    │    - AWS Load Balancer Controller       │           │
│    │    - Cluster Autoscaler                 │           │
│    └──────────────────────────────────────────┘           │
└────────────────────────────────────────────────────────────┘
```

## Key Concepts

### Amazon EKS (Elastic Kubernetes Service)

**Components:**
- **Control Plane:** Managed by AWS (API server, etcd, scheduler)
- **Data Plane:** Worker nodes (EC2 or Fargate)
- **Add-ons:** CoreDNS, kube-proxy, VPC CNI

**Benefits:**
- Managed Kubernetes control plane
- Automatic version upgrades
- Integration with AWS services
- High availability across AZs

### Managed Node Groups

**Features:**
- Automated node provisioning and lifecycle
- Auto Scaling Group integration
- Automatic security updates
- Supports multiple instance types

**vs Fargate:**
- Node Groups: More control, potentially lower cost
- Fargate: Serverless, no node management

### Kubernetes Fundamentals

**Resources:**
- **Pod:** Smallest deployable unit
- **Deployment:** Manages replica sets
- **Service:** Network abstraction for pods
- **Ingress:** HTTP/HTTPS routing
- **ConfigMap:** Configuration data
- **Secret:** Sensitive information

### AWS Load Balancer Controller

- Creates ALB/NLB for Kubernetes services
- Supports Ingress resources
- Native integration with AWS
- Replaces deprecated ALB Ingress Controller

## Prerequisites

- AWS Account
- AWS CLI configured
- kubectl installed
- eksctl installed (optional but recommended)
- Basic Kubernetes knowledge

## Deployment Options

### Option 1: eksctl (Recommended for Quick Start)

```bash
cd lab-09-eks-cluster

# Create cluster
eksctl create cluster \
  --name lab09-eks-cluster \
  --region us-east-1 \
  --nodegroup-name standard-workers \
  --node-type t3.medium \
  --nodes 2 \
  --nodes-min 2 \
  --nodes-max 6 \
  --managed

# Configure kubectl
aws eks update-kubeconfig --name lab09-eks-cluster --region us-east-1

# Verify
kubectl get nodes
```

### Option 2: CloudFormation

```bash
# Deploy VPC and EKS cluster
aws cloudformation create-stack \
  --stack-name lab09-eks-cluster \
  --template-body file://cloudformation/template.yaml \
  --parameters ParameterKey=EnvironmentName,ParameterValue=Lab09 \
  --capabilities CAPABILITY_IAM CAPABILITY_NAMED_IAM \
  --region us-east-1

# Wait for completion (15-20 minutes)
aws cloudformation wait stack-create-complete \
  --stack-name lab09-eks-cluster \
  --region us-east-1

# Configure kubectl
./scripts/configure-kubectl.sh
```

### Option 3: Terraform

```bash
cd lab-09-eks-cluster/terraform

terraform init
terraform plan
terraform apply -auto-approve

# Configure kubectl
terraform output kubeconfig_command
```

## Testing & Validation

```bash
# Run tests
./scripts/test.sh

# Expected:
# ✓ EKS cluster active
# ✓ kubectl configured
# ✓ Worker nodes ready
# ✓ Core add-ons running
# ✓ Sample deployment successful
# ✓ Service accessible
```

## Deploy Sample Application

### 1. Create Deployment

```bash
kubectl create deployment nginx --image=nginx:latest --replicas=2

# Verify
kubectl get deployments
kubectl get pods
```

### 2. Expose as Service

```bash
kubectl expose deployment nginx --type=LoadBalancer --port=80

# Get service endpoint
kubectl get service nginx
```

### 3. Deploy with YAML

```bash
cat > app-deployment.yaml <<EOF
apiVersion: apps/v1
kind: Deployment
metadata:
  name: webapp
spec:
  replicas: 3
  selector:
    matchLabels:
      app: webapp
  template:
    metadata:
      labels:
        app: webapp
    spec:
      containers:
      - name: webapp
        image: nginx:latest
        ports:
        - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: webapp-service
spec:
  type: LoadBalancer
  selector:
    app: webapp
  ports:
  - port: 80
    targetPort: 80
EOF

kubectl apply -f app-deployment.yaml
```

### 4. Configure Horizontal Pod Autoscaling

```bash
kubectl autoscale deployment webapp --cpu-percent=50 --min=2 --max=10

# Verify
kubectl get hpa
```

## Install AWS Load Balancer Controller

```bash
# Create IAM policy
curl -o iam-policy.json https://raw.githubusercontent.com/kubernetes-sigs/aws-load-balancer-controller/main/docs/install/iam_policy.json

aws iam create-policy \
  --policy-name AWSLoadBalancerControllerIAMPolicy \
  --policy-document file://iam-policy.json

# Install using Helm
helm repo add eks https://aws.github.io/eks-charts
helm install aws-load-balancer-controller eks/aws-load-balancer-controller \
  -n kube-system \
  --set clusterName=lab09-eks-cluster
```

## Cost Estimation

```bash
python3 cost-calculator/estimate.py

# Expected monthly cost: ~$150-200
# Breakdown:
# - EKS Control Plane: $73/month ($0.10/hour)
# - 2x t3.medium worker nodes: ~$61/month ($0.0416/hour each)
# - EBS volumes: ~$8/month (20GB per node)
# - ALB (if using Ingress): ~$16-20/month
# - Data transfer: ~$5-10/month
#
# Cost Optimization:
# 1. Use Fargate for serverless (no node costs)
# 2. Use Spot Instances for worker nodes (70% savings)
# 3. Right-size node instance types
# 4. Use Cluster Autoscaler to scale down
# 5. Delete idle clusters
# 6. Use Reserved Instances for steady-state nodes
# 7. Share clusters across multiple applications
```

## Cleanup

```bash
# Delete Kubernetes resources first
kubectl delete all --all

# Option 1: eksctl
eksctl delete cluster --name lab09-eks-cluster --region us-east-1

# Option 2: CloudFormation
./scripts/cleanup.sh

# Option 3: Terraform
cd terraform && terraform destroy -auto-approve
```

## Common Issues & Troubleshooting

### Issue: Nodes not joining cluster
**Solution:**
- Check node IAM role has AmazonEKSWorkerNodePolicy
- Verify security groups allow node-to-control-plane communication
- Check aws-auth ConfigMap

### Issue: Pods can't pull images
**Solution:**
- Verify nodes have internet access (NAT Gateway)
- Check IAM role has EC2ContainerRegistryReadOnly
- For private ECR, ensure proper permissions

### Issue: kubectl connection timeout
**Solution:**
- Update kubeconfig: `aws eks update-kubeconfig --name cluster-name`
- Check security group allows your IP
- Verify cluster endpoint is accessible

## Key Takeaways for SAA-C03 Exam

1. **EKS vs ECS:**
   - EKS: Full Kubernetes, complex, portable
   - ECS: AWS-native, simpler, integrated

2. **Control Plane:**
   - Managed by AWS ($0.10/hour)
   - Multi-AZ by default
   - Automatic backups and updates

3. **Worker Nodes:**
   - Managed Node Groups (recommended)
   - Self-managed nodes (more control)
   - Fargate (serverless)

4. **Networking:**
   - VPC CNI for pod networking
   - Each pod gets VPC IP address
   - Security groups for pods (optional)

5. **IAM:**
   - Cluster role (control plane)
   - Node role (worker nodes)
   - IRSA (IAM Roles for Service Accounts)

6. **Cost Optimization:**
   - Spot Instances for fault-tolerant workloads
   - Cluster Autoscaler
   - Fargate for variable workloads
   - Right-size nodes

## Next Steps

- **Advanced:** Implement GitOps with Flux/ArgoCD
- **Advanced:** Multi-cluster management
- **Security:** Pod security policies, network policies

## Additional Resources

- [Amazon EKS](https://docs.aws.amazon.com/eks/)
- [EKS Best Practices](https://aws.github.io/aws-eks-best-practices/)
- [Kubernetes Documentation](https://kubernetes.io/docs/)
- [AWS Load Balancer Controller](https://kubernetes-sigs.github.io/aws-load-balancer-controller/)

## Practice Questions

See `exam-questions/questions.md` for 10 SAA-C03 practice questions.
