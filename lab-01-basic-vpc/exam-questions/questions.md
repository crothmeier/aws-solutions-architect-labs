# Lab 01: Practice Exam Questions

## SAA-C03 Practice Questions - VPC Fundamentals

### Question 1
A company is deploying a new application on AWS. The application requires web servers in a public subnet and database servers in a private subnet. The architecture must support high availability across multiple Availability Zones. Which of the following is the MINIMUM number of subnets required?

A. 2 subnets (1 public, 1 private)
B. 3 subnets (2 public, 1 private)
C. 4 subnets (2 public, 2 private)
D. 6 subnets (3 public, 3 private)

**Answer: C**

**Explanation:**
For high availability across multiple AZs, you need at least 2 Availability Zones. Each AZ requires both a public subnet (for web servers) and a private subnet (for database servers). Therefore:
- 2 public subnets (one per AZ for web servers)
- 2 private subnets (one per AZ for database servers)
- Total: 4 subnets minimum

This is exactly what Lab 01 implements.

**Domain:** Design Resilient Architectures (26%)

---

### Question 2
You have created a VPC with CIDR block 10.0.0.0/16. You need to create a public subnet. What is the MAXIMUM number of IP addresses available in a subnet with CIDR block 10.0.1.0/24?

A. 256 IP addresses
B. 254 IP addresses
C. 251 IP addresses
D. 248 IP addresses

**Answer: C**

**Explanation:**
A /24 subnet provides 256 total IP addresses. However, AWS reserves 5 IP addresses in every subnet:
- 10.0.1.0: Network address
- 10.0.1.1: VPC router
- 10.0.1.2: DNS server
- 10.0.1.3: Future use
- 10.0.1.255: Network broadcast

Available IPs: 256 - 5 = 251 usable IP addresses

**Domain:** Design Secure Architectures (30%)

---

### Question 3
An EC2 instance in a public subnet cannot connect to the internet. The instance has a public IP address assigned. What could be the cause? (Choose TWO)

A. The subnet is not associated with a route table that has a route to an Internet Gateway
B. The VPC does not have DNS resolution enabled
C. The security group does not allow outbound traffic
D. The instance does not have an Elastic IP address
E. The Internet Gateway is not attached to the VPC

**Answer: A, E**

**Explanation:**
For an instance in a public subnet to access the internet:
1. The VPC must have an Internet Gateway attached (Option E)
2. The subnet's route table must have a route (0.0.0.0/0) pointing to the Internet Gateway (Option A)
3. The instance must have a public IP (already stated in question)
4. Security groups/NACLs must allow traffic (Option C could block outbound, but default allows all outbound)

Option B: DNS resolution is not required for internet connectivity
Option D: Either a public IP or Elastic IP works; Elastic IP is not required

**Domain:** Design High-Performing Architectures (24%)

---

### Question 4
What is the difference between a public subnet and a private subnet in a VPC?

A. Public subnets have an Internet Gateway attached; private subnets do not
B. Public subnets have a route to an Internet Gateway in their route table; private subnets do not
C. Public subnets automatically assign public IP addresses; private subnets do not
D. Public subnets are in the VPC's public CIDR range; private subnets are in the private range

**Answer: B**

**Explanation:**
The defining characteristic of a public vs. private subnet is the routing configuration:
- **Public subnet**: Has a route table with a route (0.0.0.0/0) to an Internet Gateway
- **Private subnet**: Does not have a route to an Internet Gateway

Option A: Internet Gateways attach to VPCs, not individual subnets
Option C: This is a configuration option (MapPublicIpOnLaunch) but not the defining difference
Option D: Both use private RFC 1918 IP ranges (10.0.0.0/8, 172.16.0.0/12, 192.168.0.0/16)

**Domain:** Design Secure Architectures (30%)

---

### Question 5
A company has a VPC with CIDR 10.0.0.0/16. They want to create 4 equal-sized subnets. What CIDR blocks should they use?

A. 10.0.0.0/18, 10.0.64.0/18, 10.0.128.0/18, 10.0.192.0/18
B. 10.0.0.0/24, 10.0.1.0/24, 10.0.2.0/24, 10.0.3.0/24
C. 10.0.0.0/20, 10.0.16.0/20, 10.0.32.0/20, 10.0.48.0/20
D. 10.0.0.0/22, 10.0.4.0/22, 10.0.8.0/22, 10.0.12.0/22

**Answer: A**

**Explanation:**
To divide a /16 into 4 equal parts, you need /18 subnets (16 + 2 = 18, where 2 bits create 4 subnets).

Each /18 provides 16,384 IP addresses:
- 10.0.0.0/18   = 10.0.0.0 to 10.0.63.255
- 10.0.64.0/18  = 10.0.64.0 to 10.0.127.255
- 10.0.128.0/18 = 10.0.128.0 to 10.0.191.255
- 10.0.192.0/18 = 10.0.192.0 to 10.0.255.255

Option B: /24 creates 256 subnets, not 4 equal parts
Option C: /20 creates 16 subnets
Option D: /22 creates 64 subnets

**Domain:** Design Secure Architectures (30%)

---

### Question 6
An application requires EC2 instances in private subnets to download software updates from the internet, but the instances should not be directly accessible from the internet. What is the MOST cost-effective solution?

A. Attach an Internet Gateway and create routes from private subnets
B. Deploy a NAT Gateway in a public subnet and route private subnet traffic through it
C. Use VPC endpoints for all software repositories
D. Place the instances in public subnets and use security groups to block inbound traffic

**Answer: B**

**Explanation:**
For instances in private subnets to access the internet (outbound only):
- NAT Gateway (or NAT Instance) in a public subnet allows outbound internet access
- Private subnet route table routes 0.0.0.0/0 to the NAT Gateway
- This maintains security (no inbound access) while allowing outbound

Option A: Would make the subnet public, allowing inbound access
Option C: VPC endpoints only work for specific AWS services, not general internet
Option D: Defeats the purpose of private subnets; instances would be exposed

**Note:** Lab 02 covers NAT Gateway implementation

**Domain:** Design Secure Architectures (30%)

---

### Question 7
Which of the following statements about Internet Gateways is true? (Choose TWO)

A. An Internet Gateway is highly available and redundant by default
B. You can attach multiple Internet Gateways to a single VPC for high availability
C. Internet Gateways perform Network Address Translation (NAT) for instances with public IP addresses
D. Internet Gateways charge based on data transfer
E. Internet Gateways can be attached to specific subnets

**Answer: A, C**

**Explanation:**
A. TRUE: Internet Gateways are horizontally scaled, redundant, and highly available AWS-managed components
C. TRUE: IGWs perform NAT between private IP addresses used within the VPC and public IP addresses

B. FALSE: Each VPC can have only ONE Internet Gateway attached
D. FALSE: Internet Gateways themselves are free; you pay only for data transfer out of AWS
E. FALSE: IGWs attach to VPCs, not subnets. Routing determines which subnets are public

**Domain:** Design Resilient Architectures (26%)

---

### Question 8
You need to deploy a highly available web application across two Availability Zones. The application consists of web servers (public) and application servers (private). Following AWS best practices, how should you design the VPC?

A. Create 2 public subnets in one AZ and 2 private subnets in another AZ
B. Create 1 public subnet and 1 private subnet, both spanning multiple AZs
C. Create 2 public subnets (one per AZ) and 2 private subnets (one per AZ)
D. Create 4 public subnets and 4 private subnets across both AZs

**Answer: C**

**Explanation:**
AWS best practice for high availability:
- Deploy resources across multiple AZs
- Each AZ should have its own subnets (subnets cannot span AZs)
- Match subnet tiers to application tiers

Correct design:
- Public Subnet AZ1 (web servers)
- Public Subnet AZ2 (web servers)
- Private Subnet AZ1 (app servers)
- Private Subnet AZ2 (app servers)

This is the exact architecture implemented in Lab 01.

**Domain:** Design Resilient Architectures (26%)

---

### Question 9
A Solutions Architect is designing a VPC for a new project. The project requires:
- 20 web servers
- 30 application servers
- 5 database servers
- Future growth of 50%

All servers will be in the same region but require high availability. What is the MINIMUM VPC CIDR block size recommended?

A. /28 (16 IPs)
B. /27 (32 IPs)
C. /26 (64 IPs)
D. /25 (128 IPs)

**Answer: D**

**Explanation:**
Total servers needed:
- Current: 20 + 30 + 5 = 55 instances
- With 50% growth: 55 × 1.5 = 82.5 ≈ 83 instances

For high availability, you need at least 2 AZs, requiring:
- Minimum 4 subnets (2 public, 2 private)

Each subnet needs at least: 83 ÷ 2 = 42 IPs per tier minimum

AWS reserves 5 IPs per subnet, so:
- /26 = 64 - 5 = 59 usable IPs per subnet (marginal)
- /25 = 128 - 5 = 123 usable IPs per subnet (comfortable)

/25 or larger provides adequate capacity with room for growth.

**Domain:** Design High-Performing Architectures (24%)

---

### Question 10
An EC2 instance in a private subnet needs to communicate with an EC2 instance in a public subnet within the same VPC. What is required for this communication?

A. A NAT Gateway in the public subnet
B. An Internet Gateway attached to the VPC
C. VPC Peering between the subnets
D. Security groups and/or NACLs configured to allow traffic between the subnets

**Answer: D**

**Explanation:**
For instances within the same VPC to communicate:
- They use private IP addresses (no need for public IPs or internet)
- Routing is handled automatically by the VPC's local route
- Security groups and/or NACLs must allow the traffic

Option A: NAT Gateway is for internet access, not inter-subnet communication
Option B: Internet Gateway is for internet access, not required for VPC-internal communication
Option C: VPC Peering is for connecting different VPCs, not subnets within the same VPC

Lab 05 covers Security Groups and NACLs in detail.

**Domain:** Design Secure Architectures (30%)

---

## Score Interpretation

- **9-10 correct:** Excellent understanding of VPC fundamentals
- **7-8 correct:** Good grasp, review missed concepts
- **5-6 correct:** Adequate, but needs more practice
- **Below 5:** Review Lab 01 materials and AWS VPC documentation

## Key Topics Covered

1. VPC CIDR blocks and subnet sizing
2. Public vs. Private subnets
3. Internet Gateway functionality
4. High availability architecture
5. Route tables and routing
6. Security considerations
7. IP address calculation
8. Multi-AZ design patterns

## Next Steps

- Complete Lab 02 to learn about NAT Gateways
- Complete Lab 05 for Security Groups and NACLs
- Review [AWS VPC Documentation](https://docs.aws.amazon.com/vpc/)
- Practice CIDR calculations with online tools
