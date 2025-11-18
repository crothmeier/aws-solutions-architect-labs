# Lab 04: VPN and Direct Connect Simulation

**Difficulty:** Advanced
**Estimated Time:** 90 minutes
**Cost:** ~$0.05/hour (VPN), Direct Connect simulated (not deployed due to cost)

## Objectives

By completing this lab, you will:

1. Implement Site-to-Site VPN connection between AWS and simulated on-premises
2. Configure Customer Gateway and Virtual Private Gateway
3. Understand VPN routing and BGP
4. Learn Direct Connect concepts (simulated, not deployed)
5. Compare VPN vs Direct Connect use cases
6. Implement hybrid architecture patterns
7. Configure VPN failover and high availability

## Architecture Diagram

### Site-to-Site VPN Architecture
```
┌─────────────────────────────────────────────────────────┐
│ AWS Cloud                                               │
│                                                         │
│  ┌──────────────────────────────────────────┐          │
│  │ VPC (10.0.0.0/16)                        │          │
│  │                                          │          │
│  │  ┌─────────────┐      ┌──────────────┐  │          │
│  │  │ Private EC2 │      │ Virtual      │  │          │
│  │  │ 10.0.1.10   │      │ Private      │  │          │
│  │  │             │◄─────┤ Gateway      │  │          │
│  │  └─────────────┘      │ (VGW)        │  │          │
│  │                       └──────┬───────┘  │          │
│  └──────────────────────────────┼──────────┘          │
└─────────────────────────────────┼────────────────────────┘
                                  │
                      VPN Tunnel (IPSec)
                      over Internet
                                  │
┌─────────────────────────────────┼────────────────────────┐
│ Simulated On-Premises                                   │
│                                 │                        │
│  ┌─────────────────────────────┼──────────────────────┐ │
│  │ Second VPC (192.168.0.0/16) │                      │ │
│  │                             │                      │ │
│  │  ┌──────────────┐    ┌──────▼───────┐             │ │
│  │  │ "On-Prem" EC2│    │ Customer     │             │ │
│  │  │ 192.168.1.10 │◄───┤ Gateway      │             │ │
│  │  │              │    │ (Strongswan) │             │ │
│  │  └──────────────┘    └──────────────┘             │ │
│  │                                                    │ │
│  └────────────────────────────────────────────────────┘ │
└──────────────────────────────────────────────────────────┘
```

## Key Concepts

### Site-to-Site VPN
- **IPSec tunnel** over internet between AWS and on-premises
- **Virtual Private Gateway (VGW):** AWS side of VPN
- **Customer Gateway (CGW):** Customer side of VPN (IP address)
- **Encryption:** AES-256, SHA-2
- **Bandwidth:** Up to 1.25 Gbps per tunnel
- **Cost:** $0.05/hour per VPN connection (~$36/month)

### VPN Components
1. **Virtual Private Gateway (VGW):** Attached to VPC, AWS-managed
2. **Customer Gateway:** Represents on-prem device/IP
3. **VPN Connection:** Creates 2 tunnels for HA
4. **Route Propagation:** BGP or static routes

### AWS Direct Connect (Simulated)
- **Dedicated network connection** from on-premises to AWS
- **NOT deployed in this lab** (requires physical setup, $0.30/hour + port fees)
- Provides:
  - Consistent network performance
  - Reduced bandwidth costs
  - Private connection (not over internet)
  - Supports up to 100 Gbps

### VPN vs Direct Connect

| Feature | Site-to-Site VPN | Direct Connect |
|---------|-----------------|----------------|
| Setup Time | Minutes | Days/weeks |
| Connection | Over internet | Dedicated fiber |
| Bandwidth | Up to 1.25 Gbps | Up to 100 Gbps |
| Latency | Variable | Consistent, low |
| Cost | ~$36/month | ~$220/month minimum |
| Use Case | Quick setup, backup | High bandwidth, production |
| Encryption | Built-in (IPSec) | Optional (VPN over DX) |

## Prerequisites

- Completed Labs 01-03
- Understanding of VPN concepts
- AWS CLI configured

## Deployment Options

### Option 1: CloudFormation

```bash
cd lab-04-vpn-directconnect

aws cloudformation create-stack \
  --stack-name lab04-vpn \
  --template-body file://cloudformation/template.yaml \
  --region us-east-1 \
  --capabilities CAPABILITY_IAM
```

### Option 2: Terraform

```bash
cd terraform
terraform init
terraform apply -auto-approve
```

### Option 3: Automated Script

```bash
./scripts/deploy.sh
```

## Testing & Validation

```bash
# Run tests
./scripts/test.sh

# SSH to AWS instance
ssh ec2-user@<AWS-Instance-IP>
ping 192.168.1.10  # Should reach on-prem instance via VPN

# SSH to on-prem instance
ssh ec2-user@<OnPrem-Instance-IP>
ping 10.0.1.10  # Should reach AWS instance via VPN
```

## Cost Estimation

```bash
python3 cost-calculator/estimate.py

# VPN Connection: ~$0.05/hour = ~$36/month
# EC2 instances: ~$15/month
# Total: ~$51/month (if left running)

# Direct Connect (not deployed):
# - Port fee: $0.30/hour = ~$220/month
# - Data transfer out: $0.02/GB
# - Total: ~$220+ /month minimum
```

## Cleanup

```bash
./scripts/cleanup.sh

# Important: Delete VPN connections to avoid charges
```

## Key Takeaways for SAA-C03 Exam

1. **VPN:** Quick setup, encrypted, over internet, ~1.25 Gbps, $36/month
2. **Direct Connect:** Dedicated, high bandwidth, consistent latency, expensive
3. **Hybrid Architecture:** Combine VPN (backup) + Direct Connect (primary)
4. **VGW:** AWS side, attached to VPC, handles routing
5. **CGW:** Customer device IP/config on AWS
6. **HA:** VPN creates 2 tunnels automatically
7. **Routing:** BGP (dynamic) or static routes
8. **Encryption:** VPN built-in; DX requires VPN overlay
9. **Bandwidth:** VPN 1.25 Gbps; DX up to 100 Gbps
10. **Use Case:** VPN for quick/temp; DX for production/high-bandwidth

## Direct Connect Concepts (Not Deployed)

### Direct Connect Components
1. **AWS Direct Connect Location:** Physical datacenter
2. **Virtual Interface (VIF):** Layer 3 connection
   - Private VIF: Access VPC
   - Public VIF: Access AWS public services
   - Transit VIF: Access Transit Gateway
3. **LAG (Link Aggregation Group):** Combine multiple connections
4. **Direct Connect Gateway:** Connect to multiple VPCs/regions

### When to Use Direct Connect
- Consistent network performance required
- Large data transfers (TB scale)
- Hybrid applications with low latency needs
- Regulatory requirements for private connectivity
- Multiple VPCs/regions access

## Hybrid Architecture Patterns

### Pattern 1: VPN Only
- Simple, quick setup
- Suitable for dev/test
- Cost-effective
- Variable performance

### Pattern 2: Direct Connect Only
- Production workloads
- High bandwidth
- Predictable performance
- Higher cost

### Pattern 3: Direct Connect + VPN (Recommended for Production)
- Direct Connect: Primary path
- VPN: Backup/failover
- High availability
- Best of both worlds

## Next Steps

- **Lab 05:** Network security with Security Groups and NACLs
- Practice VPN troubleshooting
- Review Direct Connect documentation

## Additional Resources

- [Site-to-Site VPN](https://docs.aws.amazon.com/vpn/latest/s2svpn/)
- [Direct Connect](https://docs.aws.amazon.com/directconnect/latest/UserGuide/)
- [Hybrid Connectivity](https://aws.amazon.com/hybrid/)

## Practice Questions

See `exam-questions/questions.md` for 10 SAA-C03 practice questions.
