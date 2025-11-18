# Lab 03: Practice Exam Questions

## SAA-C03 Practice Questions - VPC Peering and Transit Gateway

### Question 1
A company has three VPCs: VPC-A, VPC-B, and VPC-C. VPC-A is peered with VPC-B, and VPC-B is peered with VPC-C. Can resources in VPC-A communicate with resources in VPC-C?

A. Yes, through VPC-B (transitive peering)
B. No, VPC peering does not support transitive routing
C. Yes, if route tables are configured correctly
D. Yes, but only if all VPCs are in the same region

**Answer: B**

**Explanation:**
VPC Peering does NOT support transitive routing. This is a critical limitation.

In the scenario:
- VPC-A ↔ VPC-B (can communicate)
- VPC-B ↔ VPC-C (can communicate)
- VPC-A ↔ VPC-C (CANNOT communicate without direct peering)

To enable communication between A and C, you must create a direct peering connection between VPC-A and VPC-C. This is demonstrated in Lab 03 where we create 3 peering connections for 3 VPCs (mesh topology).

Alternative: Use Transit Gateway for transitive routing.

**Domain:** Design Resilient Architectures (26%)

---

### Question 2
How many VPC peering connections are required to create full mesh connectivity between 10 VPCs?

A. 10 connections
B. 20 connections
C. 45 connections
D. 90 connections

**Answer: C**

**Explanation:**
Formula for mesh topology: N × (N-1) / 2

For 10 VPCs: 10 × 9 / 2 = 45 peering connections

Examples:
- 2 VPCs = 1 connection
- 3 VPCs = 3 connections (Lab 03)
- 5 VPCs = 10 connections
- 10 VPCs = 45 connections
- 20 VPCs = 190 connections!

This demonstrates why Transit Gateway is preferred for many VPCs:
- 10 VPCs = 10 TGW attachments (vs 45 peering connections)
- Simpler management
- Transitive routing included

**Domain:** Design High-Performing Architectures (24%)

---

### Question 3
A Solutions Architect needs to connect 15 VPCs with the ability to route traffic between all VPCs. What is the MOST scalable solution?

A. Create VPC peering connections between all VPCs
B. Deploy a Transit Gateway and attach all VPCs
C. Use an Internet Gateway for inter-VPC communication
D. Deploy a VPN concentrator in one VPC

**Answer: B**

**Explanation:**
Transit Gateway is the most scalable solution:

For 15 VPCs:
- VPC Peering: 15 × 14 / 2 = 105 peering connections (management nightmare)
- Transit Gateway: 15 attachments (simple, centralized)

Transit Gateway advantages:
- Central hub for all VPCs
- Transitive routing built-in
- Easier to manage and scale
- Can connect to on-premises (VPN/Direct Connect)
- Support for thousands of VPCs

Cost consideration:
- TGW more expensive initially
- Scales better operationally
- Reduces complexity significantly

**Domain:** Design Resilient Architectures (26%)

---

### Question 4
What is the data transfer cost for VPC peering connections in the same AWS region?

A. Free (no data transfer charges)
B. $0.01/GB in each direction
C. $0.02/GB for data going out
D. Same as internet data transfer rates

**Answer: B**

**Explanation:**
VPC Peering pricing (same region):
- Connection itself: FREE
- Data transfer: $0.01/GB in each direction

Example:
- Transfer 100 GB from VPC-A to VPC-B
- Cost: 100 × $0.01 = $1.00

Cross-region VPC peering:
- Data transfer: $0.02/GB (higher cost)

Compare to Transit Gateway:
- Attachment: $0.05/hour per attachment
- Data processing: $0.02/GB

For 3 VPCs with 100 GB/month:
- VPC Peering: ~$1/month
- Transit Gateway: ~$111/month

**Domain:** Design Cost-Optimized Architectures (20%)

---

### Question 5
An organization uses Transit Gateway to connect 20 VPCs. What is the approximate monthly cost for the TGW attachments alone (not including data transfer)?

A. $36/month
B. $73/month
C. $730/month
D. $1,460/month

**Answer: C**

**Explanation:**
Transit Gateway attachment pricing:
- $0.05/hour per attachment
- 20 VPCs = 20 attachments
- Monthly: 20 × $0.05 × 730 hours = $730/month

Plus data processing: $0.02/GB

Total TGW cost formula:
```
Monthly Cost = (Attachments × $0.05 × 730) + (GB transferred × $0.02)
```

Examples:
- 1 attachment: ~$36/month
- 3 attachments: ~$109/month (Lab 03)
- 10 attachments: ~$365/month
- 20 attachments: ~$730/month

This is why VPC Peering is cheaper for small deployments!

**Domain:** Design Cost-Optimized Architectures (20%)

---

### Question 6
Which statements about VPC peering are TRUE? (Choose THREE)

A. VPC peering connections can be created between VPCs in different AWS accounts
B. Peered VPCs can have overlapping CIDR blocks
C. VPC peering supports both IPv4 and IPv6
D. VPC peering connections are encrypted by default
E. Edge-to-edge routing is supported (e.g., through VPN or Internet Gateway)
F. VPC peering uses the AWS backbone network

**Answer: A, C, F**

**Explanation:**
A. TRUE: Can peer VPCs across accounts (requires acceptance)
C. TRUE: Supports both IPv4 and IPv6 communication
F. TRUE: Uses AWS private backbone (not internet)

B. FALSE: VPCs with overlapping CIDRs CANNOT be peered
D. Misleading: Traffic is private but not explicitly "encrypted" (no encryption overhead)
E. FALSE: Edge-to-edge routing is NOT supported

Limitations:
- No transitive routing
- No overlapping CIDRs
- No edge-to-edge routing
- Bandwidth not limited (uses AWS backbone)

**Domain:** Design Secure Architectures (30%)

---

### Question 7
A company wants to implement a hub-and-spoke network topology where a central "shared services" VPC connects to multiple application VPCs. What should they use?

A. VPC peering between all VPCs
B. Transit Gateway with centralized routing
C. Internet Gateway in the shared services VPC
D. VPN connections between VPCs

**Answer: B**

**Explanation:**
Transit Gateway is ideal for hub-and-spoke topology:

Architecture:
```
        [Transit Gateway] (Hub)
         /      |      \
    VPC-1    VPC-2    VPC-3 (Spokes)
```

Benefits:
- Centralized routing control
- Easy to add/remove VPCs
- Shared services VPC accessible from all
- Can implement route table isolation

With VPC Peering (Option A):
- Need peering from each VPC to shared services
- Still doesn't provide full mesh
- Management complexity grows

Hub-and-spoke use cases:
- Shared Active Directory
- Central monitoring/logging
- Shared NAT Gateway
- Centralized security services

**Domain:** Design Resilient Architectures (26%)

---

### Question 8
Which scenario is BEST suited for VPC peering instead of Transit Gateway?

A. Connecting 25 VPCs with full mesh connectivity
B. Connecting an on-premises network to multiple VPCs
C. Connecting 2 VPCs with simple, point-to-point communication
D. Implementing complex routing policies across VPCs

**Answer: C**

**Explanation:**
VPC Peering is best for simple scenarios:

Ideal for VPC Peering:
- 2-5 VPCs
- Simple point-to-point connectivity
- Cost-sensitive deployments
- No need for transitive routing
- Example: Dev VPC ↔ Prod VPC

Ideal for Transit Gateway:
- 10+ VPCs (Option A)
- Hub-and-spoke architecture
- Hybrid connectivity (Option B)
- Complex routing (Option D)
- Transitive routing required

Cost comparison (2 VPCs):
- VPC Peering: ~$1/month (data only)
- Transit Gateway: ~$73/month (2 attachments)

Lab 03 demonstrates both for comparison.

**Domain:** Design Cost-Optimized Architectures (20%)

---

### Question 9
A Transit Gateway has 5 VPC attachments. One VPC should NOT be able to communicate with another specific VPC, while all other VPCs should have full connectivity. How can this be achieved?

A. Use security groups to block traffic
B. Create multiple Transit Gateway route tables
C. Remove the VPC attachment temporarily
D. Use Network ACLs in the VPCs

**Answer: B**

**Explanation:**
Transit Gateway route tables provide routing isolation:

Solution:
1. Create two TGW route tables:
   - Route Table 1: For VPCs with full access
   - Route Table 2: For isolated VPC
2. Associate VPCs with appropriate route tables
3. Control which routes are propagated to each table

Example scenario:
- Prod VPC should not reach Dev VPC
- Both should reach Shared Services VPC

Configuration:
```
Route Table Prod: Shared Services only
Route Table Dev: Shared Services only
Route Table Shared: Both Prod and Dev
```

Options A and D: Can help but don't control routing
Option C: Removes all connectivity (too restrictive)

**Domain:** Design Secure Architectures (30%)

---

### Question 10
True or False: VPC peering connections have a bandwidth limit imposed by AWS.

A. True - limited to 10 Gbps
B. True - limited to 25 Gbps
C. False - no bandwidth limit
D. True - limited based on instance type

**Answer: C**

**Explanation:**
VPC peering has NO bandwidth limit imposed by AWS:

- Uses AWS private backbone
- Bandwidth limited only by instance/network performance
- Can achieve high throughput (10+ Gbps)
- No bottleneck at peering connection level

Similarly, Transit Gateway:
- Supports up to 50 Gbps per VPC attachment
- Can burst higher for short periods
- Generally not a bandwidth constraint

Real limitations:
- Instance type (e.g., t3.micro ~5 Gbps, c5n.18xlarge ~100 Gbps)
- Network ACLs and security groups
- Application performance

Exam tip: VPC Peering and TGW both provide high-bandwidth connectivity using AWS backbone.

**Domain:** Design High-Performing Architectures (24%)

---

## Score Interpretation

- **9-10 correct:** Excellent understanding of VPC connectivity
- **7-8 correct:** Good grasp, review Transit Gateway features
- **5-6 correct:** Adequate, practice cost calculations
- **Below 5:** Review Lab 03 and AWS documentation

## Key Topics Covered

1. Transitive routing limitations in VPC Peering
2. Mesh topology scaling (N × (N-1) / 2 formula)
3. Transit Gateway for hub-and-spoke architecture
4. Cost comparison: VPC Peering vs Transit Gateway
5. VPC Peering limitations (CIDR overlap, edge-to-edge)
6. Transit Gateway route tables for isolation
7. Bandwidth characteristics
8. Cross-account peering
9. Use case selection criteria
10. Hub-and-spoke network design

## Key Facts for SAA-C03

1. **No Transitive Routing:** VPC Peering's biggest limitation
2. **Mesh Formula:** N(N-1)/2 connections for N VPCs
3. **TGW Cost:** $0.05/hour per attachment (~$36/month)
4. **VPC Peering Cost:** $0.01/GB same region (connection free)
5. **TGW Advantage:** Transitive routing, scalability, centralized control
6. **Peering Advantage:** Lower cost for simple scenarios
7. **No CIDR Overlap:** Cannot peer VPCs with overlapping addresses
8. **Bandwidth:** No AWS-imposed limit (VPC Peering or TGW)
9. **Route Tables:** TGW supports multiple for isolation
10. **Break-even:** ~10+ VPCs favor Transit Gateway

## Next Steps

- Complete Lab 04 for VPN and Direct Connect
- Complete Lab 05 for Network Security
- Review [VPC Peering Guide](https://docs.aws.amazon.com/vpc/latest/peering/)
- Review [Transit Gateway Guide](https://docs.aws.amazon.com/vpc/latest/tgw/)
