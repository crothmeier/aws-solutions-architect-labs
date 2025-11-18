# Lab 05: Network Security - Practice Questions

## Question 1
What is the main difference between Security Groups and NACLs?
A. Security Groups are stateful, NACLs are stateless
B. Security Groups are stateless, NACLs are stateful
C. Both are stateful
D. Both are stateless

**Answer: A** - Security Groups are stateful (return traffic auto-allowed). NACLs are stateless (must explicitly allow return traffic).

## Question 2
Security Groups operate at which level?
A. Subnet level
B. Instance/ENI level
C. VPC level
D. Region level

**Answer: B** - Instance/ENI level.

## Question 3
Can Security Groups have deny rules?
A. Yes
B. No
C. Only for outbound traffic
D. Only for inbound traffic

**Answer: B** - Security Groups only support ALLOW rules (implicit deny for everything else).

## Question 4
How are NACL rules evaluated?
A. All rules evaluated
B. Lowest rule number first
C. Highest rule number first
D. Randomly

**Answer: B** - Rules evaluated in order, starting with lowest number.

## Question 5
What is the default NACL behavior?
A. Deny all
B. Allow all
C. Allow inbound, deny outbound
D. Deny inbound, allow outbound

**Answer: B** - Default NACL allows all traffic.

## Question 6
How many security groups can be attached to an instance?
A. 1
B. 3
C. 5
D. Unlimited

**Answer: C** - Up to 5 security groups per instance.

## Question 7
For a web server accepting HTTP traffic, what ephemeral port range must be allowed in NACL outbound rules?
A. 80
B. 443
C. 1024-65535
D. 0-1023

**Answer: C** - Ephemeral ports (1024-65535) for return traffic.

## Question 8
Which provides defense in depth?
A. Security Groups only
B. NACLs only
C. Both Security Groups and NACLs (multi-layer)
D. Neither

**Answer: C** - Use both for defense in depth.

## Question 9
Do Security Group changes apply immediately?
A. Yes
B. No, requires restart
C. Only for new instances
D. After 5 minutes

**Answer: A** - Changes apply immediately.

## Question 10
What can be specified as source in Security Group rules?
A. IP address/CIDR only
B. Security Group ID only
C. Both IP/CIDR and Security Group ID
D. Neither

**Answer: C** - Can specify IP/CIDR or another Security Group ID.
