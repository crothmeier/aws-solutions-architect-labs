# Lab 02: Practice Exam Questions

## SAA-C03 Practice Questions - NAT Gateway and Bastion Hosts

### Question 1
A company has EC2 instances in private subnets that need to download software patches from the internet. The instances should NOT be accessible from the internet. What is the MOST appropriate solution?

A. Move the instances to public subnets and use security groups to block inbound traffic
B. Deploy a NAT Gateway in a public subnet and update private subnet route tables
C. Attach an Internet Gateway directly to the private subnets
D. Use VPC peering to connect to another VPC with internet access

**Answer: B**

**Explanation:**
NAT Gateway is specifically designed for this use case:
- Deployed in a public subnet (with route to Internet Gateway)
- Private subnet route table has route (0.0.0.0/0) pointing to NAT Gateway
- Allows outbound internet access from private instances
- Does NOT allow inbound connections from the internet
- Fully managed by AWS (no maintenance required)

Option A: Makes instances publicly accessible (security risk)
Option C: Internet Gateways attach to VPCs, not subnets; would still need NAT
Option D: Unnecessary complexity; doesn't solve the core problem

**Domain:** Design Secure Architectures (30%)

---

### Question 2
An organization is implementing a NAT Gateway solution for high availability. They have private subnets in two Availability Zones. What is the correct NAT Gateway architecture?

A. Deploy one NAT Gateway in one AZ and route both private subnets to it
B. Deploy one NAT Gateway in each AZ and route each private subnet to the NAT Gateway in its AZ
C. Deploy two NAT Gateways in the same AZ for redundancy
D. Deploy one NAT Gateway shared across both public subnets

**Answer: B**

**Explanation:**
For high availability with NAT Gateways:
- Deploy one NAT Gateway in EACH Availability Zone
- Each private subnet routes to the NAT Gateway in the SAME AZ
- If one AZ fails, only that AZ's resources are affected
- Prevents cross-AZ data transfer charges
- This is exactly what Lab 02 implements

Option A: Single point of failure; if AZ goes down, both subnets lose internet access
Option C: Both in same AZ = still single point of failure at AZ level
Option D: Not architecturally sound; NAT Gateways are deployed in specific subnets

**Domain:** Design Resilient Architectures (26%)

---

### Question 3
A Solutions Architect is evaluating NAT Gateway vs NAT Instance for a production workload. Which statements are TRUE about NAT Gateways? (Choose TWO)

A. NAT Gateways automatically scale up to 45 Gbps
B. NAT Gateways can be used as bastion hosts
C. NAT Gateways are managed by AWS and require no maintenance
D. NAT Gateways cost less than NAT instances
E. NAT Gateways support security group attachments

**Answer: A, C**

**Explanation:**
NAT Gateway characteristics:
A. TRUE: Auto-scales from 5 Gbps to 45 Gbps
C. TRUE: Fully managed service (no patching, updates, or maintenance)

B. FALSE: NAT Gateways CANNOT be used as bastion hosts (they don't allow SSH)
D. FALSE: NAT Gateways cost MORE (~$32/month vs ~$7.50/month for t3.micro NAT instance)
E. FALSE: NAT Gateways do NOT support security groups (only NACLs apply)

**Domain:** Design High-Performing Architectures (24%)

---

### Question 4
What is required for a NAT Gateway to function properly? (Choose THREE)

A. An Elastic IP address
B. Deployment in a public subnet
C. A route to an Internet Gateway from the NAT Gateway's subnet
D. Deployment in a private subnet
E. A security group allowing outbound traffic
F. A route in private subnet pointing to the NAT Gateway

**Answer: A, B, C, F**

**Explanation:**
NAT Gateway requirements:
A. TRUE: Must have an Elastic IP address associated
B. TRUE: Must be deployed in a PUBLIC subnet
C. TRUE: The public subnet must have a route to an Internet Gateway
F. TRUE: Private subnets must route 0.0.0.0/0 to the NAT Gateway

D. FALSE: NAT Gateway goes in PUBLIC subnet, not private
E. FALSE: NAT Gateways don't use security groups

Complete flow:
Private Instance → NAT Gateway (in public subnet) → Internet Gateway → Internet

**Domain:** Design Secure Architectures (30%)

---

### Question 5
A company is concerned about the cost of running NAT Gateways 24/7 in their development environment. What cost optimization strategies should they consider? (Choose TWO)

A. Use a single NAT Gateway for all private subnets instead of one per AZ
B. Replace NAT Gateways with NAT instances
C. Deploy NAT Gateways only in production; use VPC endpoints in development
D. Use larger NAT Gateway instances for better performance
E. Schedule automatic deletion and recreation of NAT Gateways during off-hours

**Answer: A, B**

**Explanation:**
Cost optimization for NAT Gateways:
A. CORRECT: Using one NAT Gateway saves ~$32/month (trade-off: no HA)
B. CORRECT: NAT instance (~$7.50/month) vs NAT Gateway (~$32/month) saves ~$25/month

C. Partially correct but VPC endpoints only work for AWS services, not general internet
D. FALSE: NAT Gateways don't have "instance sizes"; they auto-scale
E. Possible but complex; better to use NAT instance or delete entire environment

NAT Gateway costs:
- $0.045/hour = ~$32.85/month per NAT Gateway
- Data processing: $0.045/GB
- For 2 NAT Gateways: ~$65/month minimum

**Domain:** Design Cost-Optimized Architectures (20%)

---

### Question 6
An administrator needs to SSH into private EC2 instances for maintenance. What is the most secure approach using a bastion host?

A. Place bastion in private subnet and use VPN to connect
B. Place bastion in public subnet with security group allowing SSH from 0.0.0.0/0
C. Place bastion in public subnet with security group allowing SSH from specific IP addresses only
D. Place bastion in public subnet and use the same security group as private instances

**Answer: C**

**Explanation:**
Bastion host best practices:
C. CORRECT:
- Bastion in PUBLIC subnet (needs to be accessible from internet)
- Security group restricts SSH to specific known IP addresses (your office/home IP)
- Principle of least privilege
- This is what Lab 02 implements with BastionSSHLocation parameter

A. Bastion in private subnet defeats its purpose (can't connect from internet)
B. Allowing SSH from 0.0.0.0/0 is security risk (exposed to brute force attacks)
D. Security groups should be role-specific; bastion and private instances have different requirements

Additional security measures:
- Use SSH key authentication (no passwords)
- Enable SSH session logging
- Consider AWS Systems Manager Session Manager (no bastion needed)

**Domain:** Design Secure Architectures (30%)

---

### Question 7
A private EC2 instance needs to download updates from the internet. Which route table configuration is correct?

A. Private subnet route table: 0.0.0.0/0 → Internet Gateway
B. Private subnet route table: 0.0.0.0/0 → NAT Gateway
C. Private subnet route table: 0.0.0.0/0 → Virtual Private Gateway
D. Private subnet route table: No default route needed

**Answer: B**

**Explanation:**
Correct routing for private subnet internet access:
B. CORRECT: Private subnet routes 0.0.0.0/0 to NAT Gateway

Route table configuration:
```
Private Subnet Route Table:
- 10.0.0.0/16 → local (VPC CIDR)
- 0.0.0.0/0 → nat-xxxxx (NAT Gateway)

Public Subnet Route Table (where NAT Gateway lives):
- 10.0.0.0/16 → local
- 0.0.0.0/0 → igw-xxxxx (Internet Gateway)
```

Option A: Would make subnet public (instances would need public IPs)
Option C: VPG is for VPN connections, not internet access
Option D: Without default route, instances can't reach internet

**Domain:** Design High-Performing Architectures (24%)

---

### Question 8
An organization has deployed 2 NAT Gateways (one in each AZ) but is experiencing cross-AZ data transfer charges. What is the likely cause?

A. NAT Gateways always incur cross-AZ charges
B. Private subnets in both AZs are routing to the same NAT Gateway
C. Internet Gateway is in only one AZ
D. Elastic IPs are allocated in different regions

**Answer: B**

**Explanation:**
Cross-AZ data transfer issue:
B. CORRECT: If both private subnets route to NAT Gateway in only one AZ, traffic from the other AZ crosses AZ boundary

Correct architecture (to avoid cross-AZ charges):
- Private Subnet AZ1 → NAT Gateway in AZ1
- Private Subnet AZ2 → NAT Gateway in AZ2
- Each AZ handles its own traffic

AWS charges for cross-AZ data transfer:
- Within same AZ: Free
- Cross-AZ: $0.01/GB in each direction
- Can add up with high data volumes

Option A: FALSE if architected correctly (same-AZ routing)
Option C: Internet Gateways are regional, not AZ-specific
Option D: Regions and AZs are different concepts

**Domain:** Design Cost-Optimized Architectures (20%)

---

### Question 9
Which AWS service provides a more secure alternative to bastion hosts for accessing private EC2 instances?

A. AWS Direct Connect
B. AWS Systems Manager Session Manager
C. AWS Client VPN
D. AWS PrivateLink

**Answer: B**

**Explanation:**
Modern alternatives to bastion hosts:
B. CORRECT: AWS Systems Manager Session Manager
- No bastion host needed
- No open inbound ports (no security group rules for SSH)
- No SSH keys to manage
- Built-in audit logging to CloudTrail
- Access through AWS Console or CLI
- Requires SSM Agent on instances

Benefits over bastion host:
- No infrastructure to maintain
- Better security (no exposed SSH port)
- Centralized access control via IAM
- Session recording and auditing
- No additional cost

Option A: Direct Connect is for dedicated network connection from on-premises
Option C: Client VPN works but requires VPN infrastructure
Option D: PrivateLink is for private access to services, not instance SSH

**Note:** Session Manager is covered in advanced labs

**Domain:** Design Secure Architectures (30%)

---

### Question 10
A company's private subnet instances are failing to download updates from the internet. The NAT Gateway is deployed and route tables are configured. What else should be checked? (Choose TWO)

A. NAT Gateway state is "available"
B. Elastic IP is associated with the NAT Gateway
C. Private instances have public IP addresses
D. Network ACLs allow outbound traffic on required ports
E. NAT Gateway security group allows outbound traffic

**Answer: A, D**

**Explanation:**
Troubleshooting NAT Gateway connectivity:
A. CORRECT: NAT Gateway must be in "available" state
- States: pending | available | deleting | deleted | failed
- Only "available" state is functional

D. CORRECT: NACLs (Network ACLs) must allow traffic
- NACLs are stateless (need both inbound and outbound rules)
- Default NACL allows all traffic
- Custom NACLs might block traffic

Troubleshooting checklist:
1. ✓ NAT Gateway state is "available"
2. ✓ Elastic IP is associated (covered by answer A)
3. ✓ Private route table has route to NAT Gateway
4. ✓ Public subnet route table has route to Internet Gateway
5. ✓ NACLs allow required traffic
6. ✓ Security groups on instances allow outbound traffic

B. Important but typically checked when NAT is deployed
C. FALSE: Private instances should NOT have public IPs
E. FALSE: NAT Gateways don't use security groups

**Domain:** Design High-Performing Architectures (24%)

---

## Score Interpretation

- **9-10 correct:** Excellent understanding of NAT Gateway and bastion architecture
- **7-8 correct:** Good grasp, review cost optimization concepts
- **5-6 correct:** Adequate, but practice NAT Gateway troubleshooting
- **Below 5:** Review Lab 02 materials and AWS NAT Gateway documentation

## Key Topics Covered

1. NAT Gateway fundamentals and architecture
2. NAT Gateway vs NAT Instance comparison
3. High availability with NAT Gateways
4. Bastion host security best practices
5. Cost optimization strategies
6. Route table configuration for private subnets
7. Cross-AZ data transfer considerations
8. Troubleshooting NAT Gateway connectivity
9. Modern alternatives (Session Manager)
10. Elastic IP requirements

## Key Facts to Remember for SAA-C03

1. **NAT Gateway Cost:** ~$0.045/hour + $0.045/GB data = ~$32/month minimum
2. **High Availability:** One NAT Gateway per AZ
3. **Bandwidth:** 5 Gbps baseline, auto-scales to 45 Gbps
4. **Elastic IP:** Required for NAT Gateway
5. **Security Groups:** NOT supported on NAT Gateways
6. **Bastion Host:** Place in public subnet, restrict to specific IPs
7. **Routing:** Private subnet → NAT Gateway → Internet Gateway → Internet
8. **Cross-AZ Traffic:** Route each AZ's private subnets to NAT Gateway in same AZ
9. **Managed Service:** NAT Gateway is fully managed (no patching)
10. **Alternative:** Systems Manager Session Manager eliminates need for bastion

## Next Steps

- Complete Lab 03 to learn about VPC Peering and Transit Gateway
- Complete Lab 04 for VPN and Direct Connect concepts
- Complete Lab 05 for Security Groups and NACLs deep dive
- Review [AWS NAT Gateway Documentation](https://docs.aws.amazon.com/vpc/latest/userguide/vpc-nat-gateway.html)
- Practice cost optimization scenarios
