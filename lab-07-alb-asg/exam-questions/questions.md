# Lab 07: Practice Exam Questions

## SAA-C03 Practice Questions - Application Load Balancer and Auto Scaling

### Question 1
A company uses an ALB to distribute traffic to EC2 instances in an Auto Scaling group. The application stores session data locally on instances. Users report losing their sessions when instances scale. What is the BEST solution?

A. Enable sticky sessions on the ALB target group
B. Store session data in Amazon ElastiCache
C. Increase health check grace period
D. Set minimum instance count equal to maximum

**Answer: B**

**Explanation:** Store session data externally in ElastiCache or DynamoDB for stateless architecture. Sticky sessions (A) work but reduce load distribution and create single points of failure. B provides high availability and proper scaling.

**Domain:** Design Resilient Architectures (26%)

---

### Question 2
An ALB routes traffic to instances but health checks are failing. Security groups are configured correctly. What could cause this?

A. Health check path doesn't exist on instances
B. ALB is in the wrong subnet
C. Target group deregistration delay is too long
D. Sticky sessions are disabled

**Answer: A**

**Explanation:** Health check must return 200 OK from the specified path. If the path (e.g., /health) doesn't exist or returns 404/500, targets are marked unhealthy.

**Domain:** Design High-Performing Architectures (24%)

---

### Question 3
A web application requires path-based routing: /api/* to backend servers, /images/* to S3. Which load balancer supports this?

A. Classic Load Balancer
B. Network Load Balancer
C. Application Load Balancer
D. Gateway Load Balancer

**Answer: C**

**Explanation:** Only ALB supports Layer 7 content-based routing (path, host, headers, query strings). NLB is Layer 4, CLB has limited Layer 7 support.

**Domain:** Design High-Performing Architectures (24%)

---

### Question 4
To optimize costs for an ALB serving multiple microservices, what should you do?

A. Create separate ALBs for each microservice
B. Use one ALB with multiple target groups and path-based routing
C. Use Network Load Balancer instead
D. Create ALBs in different regions

**Answer: B**

**Explanation:** One ALB can serve multiple applications using path-based or host-based routing to different target groups. Shares the ALB base cost ($16.20/month) across all applications.

**Domain:** Design Cost-Optimized Architectures (20%)

---

### Question 5
An ALB must handle 500,000 new connections per second. Which metric determines the number of LCUs charged?

A. Processed bytes
B. New connections per second
C. Active connections
D. All of the above

**Answer: D**

**Explanation:** LCU is calculated on the maximum of: new connections/sec, active connections/min, processed bytes, rule evaluations. You're charged for the dimension with the highest usage.

**Domain:** Design Cost-Optimized Architectures (20%)

---

### Question 6
A security requirement mandates SSL/TLS termination at the load balancer. How should you implement this with ALB?

A. Install SSL certificates on EC2 instances
B. Use ACM to provision a certificate and attach to ALB HTTPS listener
C. Use CloudFront in front of ALB
D. Configure SSL on target group

**Answer: B**

**Explanation:** ALB supports HTTPS listeners with certificates from ACM (free) or IAM. SSL termination at ALB offloads encryption from instances and centralizes certificate management.

**Domain:** Design Secure Architectures (30%)

---

### Question 7
An Auto Scaling group uses ELB health checks. An instance fails health checks but is still running. What happens?

A. Instance is marked unhealthy but continues serving traffic
B. ASG terminates and replaces the instance
C. ALB stops sending traffic but ASG keeps instance
D. Instance is rebooted automatically

**Answer: B**

**Explanation:** With ELB health check type, ASG terminates instances that fail ALB health checks and launches replacements. Ensures only healthy instances are maintained.

**Domain:** Design Resilient Architectures (26%)

---

### Question 8
You need to gradually shift traffic from old to new application version. What ALB feature helps?

A. Sticky sessions
B. Weighted target groups
C. Path-based routing
D. Connection draining

**Answer: B**

**Explanation:** Weighted target groups allow traffic distribution (e.g., 90% old, 10% new) for blue/green or canary deployments. Gradually shift weights to complete migration.

**Domain:** Design High-Performing Architectures (24%)

---

### Question 9
An ALB serves traffic from instances in private subnets. What is required for this setup?

A. NAT Gateway for instances to reach internet
B. Public IP addresses on instances
C. ALB in public subnets, instances in private subnets
D. VPC peering to another VPC

**Answer: C**

**Explanation:** ALB must be in public subnets (internet-facing) with route to IGW. Instances can be in private subnets. ALB forwards traffic to instances via private IPs.

**Domain:** Design Secure Architectures (30%)

---

### Question 10
What is the deregistration delay (connection draining) in ALB?

A. Time ALB waits before removing unhealthy targets
B. Time ALB waits for in-flight requests to complete before deregistering a target
C. Time between health checks
D. Maximum time for target response

**Answer: B**

**Explanation:** Deregistration delay (0-3600 seconds, default 300) is the time ALB waits for existing connections to complete before removing a target during scale-in or deployment.

**Domain:** Design Resilient Architectures (26%)

---

## Study Tips

**ALB Key Concepts:**
- Layer 7 load balancing (HTTP/HTTPS)
- Content-based routing (path, host, headers)
- Multiple target groups per ALB
- Integration with AWS WAF, Cognito
- SSL/TLS termination with ACM

**Target Groups:**
- Targets: instances, IPs, Lambda, ALB
- Health checks: protocol, path, interval, thresholds
- Attributes: deregistration delay, stickiness

**Scaling Best Practices:**
- Use target tracking for simplicity
- Base scaling on ALB metrics (RequestCount, ResponseTime)
- Set appropriate health check grace period
- Use ELB health checks with ASG

**Cost Optimization:**
- Share ALB across applications
- Monitor and optimize LCU usage
- Use caching to reduce requests
- Consider NLB for pure Layer 4 needs
