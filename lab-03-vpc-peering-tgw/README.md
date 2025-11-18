# Lab 03: VPC Peering and Transit Gateway

**Difficulty:** Intermediate-Advanced
**Estimated Time:** 75 minutes
**Cost:** ~$1-2/hour (Transit Gateway), ~$0.10/hour (VPC Peering)

## Objectives

By completing this lab, you will:

1. Create three VPCs to simulate multi-VPC architectures
2. Implement VPC Peering connections between VPCs
3. Understand transitive routing limitations in VPC Peering
4. Deploy AWS Transit Gateway as a scalable connectivity solution
5. Configure routing for hub-and-spoke architecture
6. Compare VPC Peering vs Transit Gateway use cases
7. Understand cost implications of different connectivity options

## Architecture Diagram

### Part 1: VPC Peering (Mesh Topology)
```
┌─────────────────────┐         ┌─────────────────────┐
│   VPC A (Dev)       │◄───────►│   VPC B (Prod)      │
│   10.1.0.0/16       │ Peering │   10.2.0.0/16       │
│                     │         │                     │
│   EC2: 10.1.1.10    │         │   EC2: 10.2.1.10    │
└──────────┬──────────┘         └──────────┬──────────┘
           │                               │
           │         Peering               │
           │          ┌──────┐             │
           └──────────►      ◄─────────────┘
                      │      │
                ┌─────┴──────┴─────┐
                │   VPC C (Shared) │
                │   10.3.0.0/16    │
                │                  │
                │  EC2: 10.3.1.10  │
                └──────────────────┘

Note: No transitive routing! A cannot reach B through C.
```

### Part 2: Transit Gateway (Hub-and-Spoke)
```
                   ┌──────────────────────┐
                   │  Transit Gateway     │
                   │  (Central Hub)       │
                   └──────────┬───────────┘
                              │
           ┌──────────────────┼──────────────────┐
           │                  │                  │
           ▼                  ▼                  ▼
    ┌─────────────┐    ┌─────────────┐   ┌─────────────┐
    │  VPC A      │    │  VPC B      │   │  VPC C      │
    │  Dev        │    │  Prod       │   │  Shared     │
    │  10.1.0.0/16│    │  10.2.0.0/16│   │  10.3.0.0/16│
    └─────────────┘    └─────────────┘   └─────────────┘

All VPCs can communicate with each other through TGW!
```

## Key Concepts

### VPC Peering
- **Point-to-point** connection between two VPCs
- Private IPv4 or IPv6 communication
- **No transitive routing:** If A↔B and B↔C are peered, A cannot reach C
- Regional or cross-region support
- No bandwidth limit (uses AWS backbone)
- **Cost:** $0.01/GB for data transfer (same region)

### VPC Peering Limitations
1. **No Transitive Peering:** Must create mesh for full connectivity
2. **CIDR Overlap:** Cannot peer VPCs with overlapping CIDR blocks
3. **Scaling:** For N VPCs, need N(N-1)/2 peering connections
   - 3 VPCs = 3 connections
   - 10 VPCs = 45 connections (management nightmare!)
4. **Edge-to-Edge Routing:** Cannot route through Internet Gateway, VPN, etc.

### Transit Gateway
- **Central hub** for connecting multiple VPCs
- Supports transitive routing
- Single gateway can connect thousands of VPCs
- Can connect to on-premises via VPN or Direct Connect
- **Cost:** $0.05/hour per attachment + $0.02/GB data processing
- Regional service (can peer between regions)

### When to Use What?

| Use Case | Solution |
|----------|----------|
| Connect 2-3 VPCs, low complexity | VPC Peering |
| Connect many VPCs (10+) | Transit Gateway |
| Need transitive routing | Transit Gateway |
| Need central routing control | Transit Gateway |
| Connect VPCs + on-premises | Transit Gateway |
| Cost-sensitive, simple setup | VPC Peering |

## Prerequisites

- Completed Lab 01 and Lab 02
- AWS CLI configured
- Understanding of CIDR blocks and routing

## Deployment Options

### Option 1: CloudFormation

```bash
cd lab-03-vpc-peering-tgw

# Deploy VPC Peering architecture
aws cloudformation create-stack \
  --stack-name lab03-vpc-peering \
  --template-body file://cloudformation/template.yaml \
  --parameters ParameterKey=DeploymentType,ParameterValue=VPCPeering \
  --region us-east-1

# Deploy Transit Gateway architecture
aws cloudformation create-stack \
  --stack-name lab03-transit-gateway \
  --template-body file://cloudformation/template.yaml \
  --parameters ParameterKey=DeploymentType,ParameterValue=TransitGateway \
  --region us-east-1
```

### Option 2: Terraform

```bash
cd lab-03-vpc-peering-tgw/terraform

terraform init
terraform plan
terraform apply -auto-approve
```

### Option 3: Automated Script

```bash
cd lab-03-vpc-peering-tgw
./scripts/deploy.sh
```

## Testing & Validation

### Test VPC Peering

```bash
# SSH to instance in VPC A
ssh ec2-user@<VPC-A-Public-IP>

# Ping instance in VPC B (should work - direct peering)
ping 10.2.1.10

# Ping instance in VPC C (should work - direct peering)
ping 10.3.1.10

# From VPC A, try to reach VPC B through VPC C
# This will FAIL - no transitive routing in VPC Peering!
```

### Test Transit Gateway

```bash
# All VPCs can reach each other through TGW
# From VPC A:
ping 10.2.1.10  # VPC B (works!)
ping 10.3.1.10  # VPC C (works!)

# From VPC B:
ping 10.1.1.10  # VPC A (works!)
ping 10.3.1.10  # VPC C (works!)
```

## Manual Verification Steps

### Verify VPC Peering Connections

```bash
# List all peering connections
aws ec2 describe-vpc-peering-connections \
  --filters "Name=status-code,Values=active"

# Check route tables
aws ec2 describe-route-tables \
  --filters "Name=tag:Lab,Values=Lab03"
```

### Verify Transit Gateway

```bash
# Describe Transit Gateway
aws ec2 describe-transit-gateways

# List TGW attachments
aws ec2 describe-transit-gateway-attachments

# Check TGW route table
aws ec2 describe-transit-gateway-route-tables
```

## Cost Estimation

```bash
# Run cost calculator
python3 cost-calculator/estimate.py

# VPC Peering costs (3 VPCs):
# - Peering connections: Free
# - Data transfer: $0.01/GB same region
# - Monthly estimate: ~$5-10 (data dependent)

# Transit Gateway costs:
# - TGW hourly: $0.05/hour = ~$36/month
# - 3 attachments: 3 × $0.05/hour = ~$109/month
# - Data processing: $0.02/GB
# - Monthly estimate: ~$150-200
```

### Cost Comparison

| Solution | Setup Cost | Monthly (3 VPCs) | Monthly (20 VPCs) |
|----------|-----------|------------------|-------------------|
| VPC Peering | Free | ~$5-10 | ~$50-100 |
| Transit Gateway | Free | ~$150 | ~$800 |

**Conclusion:** VPC Peering is cheaper for few VPCs; TGW scales better for many VPCs.

## Cleanup

```bash
# Important: Clean up to avoid charges
./scripts/cleanup.sh

# Or manually
aws cloudformation delete-stack --stack-name lab03-transit-gateway
aws cloudformation delete-stack --stack-name lab03-vpc-peering
```

## Common Issues & Troubleshooting

### Issue: VPC Peering connection in "pending-acceptance" state
**Solution:** Accept the peering connection
```bash
aws ec2 accept-vpc-peering-connection \
  --vpc-peering-connection-id pcx-xxxxx
```

### Issue: Cannot ping between peered VPCs
**Solutions:**
1. Check route tables have routes to peer VPC CIDR
2. Verify security groups allow ICMP
3. Ensure peering connection is "active"
4. Check for CIDR overlap

### Issue: High Transit Gateway costs
**Solution:** Consider VPC Peering for simple use cases; delete TGW when not in use

## Key Takeaways for SAA-C03 Exam

1. **VPC Peering:** Point-to-point, no transitive routing, no bandwidth limit
2. **Transit Gateway:** Hub-and-spoke, transitive routing, scales to thousands of VPCs
3. **No Transitive Peering:** Major limitation of VPC Peering
4. **CIDR Overlap:** Cannot peer VPCs with overlapping CIDRs
5. **Cost Model:** VPC Peering cheaper for few VPCs; TGW better for scale
6. **Scaling:** N VPCs need N(N-1)/2 peering connections
7. **Regional:** Both are regional services (can peer across regions)
8. **Route Propagation:** TGW supports automatic route propagation
9. **Bandwidth:** Both use AWS backbone (no internet)
10. **Use Cases:** Peering for simple; TGW for complex/hybrid architectures

## Advanced Topics

### Transit Gateway Route Tables
- Multiple route tables for isolation
- Associate different VPCs with different route tables
- Control which VPCs can communicate

### Cross-Region Peering
- VPC Peering across regions
- Transit Gateway inter-region peering
- Data transfer costs higher

### Shared Services VPC
- Common pattern: shared services in one VPC
- All other VPCs connect to it (via Peering or TGW)
- Examples: Active Directory, monitoring tools

## Next Steps

- **Lab 04:** VPN and Direct Connect for hybrid connectivity
- **Lab 05:** Network security with Security Groups and NACLs
- **Lab 06:** Implement shared services VPC pattern

## Additional Resources

- [VPC Peering](https://docs.aws.amazon.com/vpc/latest/peering/)
- [Transit Gateway](https://docs.aws.amazon.com/vpc/latest/tgw/)
- [VPC Peering vs Transit Gateway](https://aws.amazon.com/blogs/networking-and-content-delivery/)

## Practice Questions

See `exam-questions/questions.md` for 10 SAA-C03 practice questions related to this lab.
