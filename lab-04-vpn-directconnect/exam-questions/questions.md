# Lab 04: VPN and Direct Connect - Practice Questions

## Question 1
What is the bandwidth limit for a single VPN tunnel?
A. 1.25 Gbps
B. 10 Gbps
C. 100 Gbps
D. No limit

**Answer: A** - VPN tunnels support up to 1.25 Gbps per tunnel.

## Question 2
How many tunnels does AWS Site-to-Site VPN create by default?
A. 1
B. 2
C. 3
D. 4

**Answer: B** - Two tunnels for high availability.

## Question 3
What is required on the customer side for Site-to-Site VPN?
A. Direct Connect Gateway
B. Customer Gateway
C. Transit Gateway
D. Internet Gateway

**Answer: B** - Customer Gateway represents the customer's VPN device.

## Question 4
What is the main advantage of Direct Connect over VPN?
A. Encryption
B. Cost
C. Consistent bandwidth and lower latency
D. Faster setup

**Answer: C** - Direct Connect provides consistent, predictable performance.

## Question 5
How long does it typically take to provision Direct Connect?
A. Minutes
B. Hours
C. Days to weeks
D. Months

**Answer: C** - Requires physical fiber setup.

## Question 6
What is the cost of a VPN connection per hour?
A. $0.01/hour
B. $0.05/hour
C. $0.10/hour
D. Free

**Answer: B** - $0.05/hour (~$36/month).

## Question 7
For hybrid architecture, what is the recommended approach?
A. VPN only
B. Direct Connect only
C. Direct Connect (primary) + VPN (backup)
D. Multiple VPNs

**Answer: C** - Provides high availability.

## Question 8
What protocol does Site-to-Site VPN use?
A. SSL/TLS
B. IPSec
C. SSH
D. HTTP

**Answer: B** - IPSec for encryption.

## Question 9
What is a Virtual Private Gateway (VGW)?
A. Customer's VPN device
B. AWS side of VPN connection
C. Internet Gateway
D. NAT Gateway

**Answer: B** - VGW is the AWS-managed VPN endpoint.

## Question 10
What is the typical bandwidth for Direct Connect?
A. 1 Gbps maximum
B. 10 Gbps maximum
C. Up to 100 Gbps
D. 1.25 Gbps

**Answer: C** - Direct Connect supports up to 100 Gbps.
