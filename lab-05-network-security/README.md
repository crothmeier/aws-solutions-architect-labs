# Lab 05: Network Security with Security Groups and NACLs

**Difficulty:** Intermediate
**Estimated Time:** 60 minutes
**Cost:** ~$0.02/hour

## Objectives

1. Understand Security Groups (stateful) vs NACLs (stateless)
2. Implement multi-layer security architecture
3. Configure allow/deny rules effectively
4. Understand rule evaluation order
5. Implement DDoS protection concepts with AWS Shield
6. Apply security best practices

## Key Concepts

### Security Groups (Stateful)
- **Instance-level** firewall
- **Stateful:** Return traffic automatically allowed
- **Allow rules only** (implicit deny)
- **Source/destination:** IP, CIDR, or security group
- Up to 5 security groups per instance
- Changes apply immediately

### Network ACLs (Stateless)
- **Subnet-level** firewall
- **Stateless:** Must explicitly allow return traffic
- **Allow and Deny rules**
- **Rule numbers:** Evaluated in order (lowest first)
- One NACL per subnet
- Default NACL allows all traffic

### Security Groups vs NACLs

| Feature | Security Groups | NACLs |
|---------|----------------|--------|
| Level | Instance | Subnet |
| State | Stateful | Stateless |
| Rules | Allow only | Allow + Deny |
| Order | All evaluated | Numbered order |
| Return Traffic | Auto-allowed | Must be explicit |

## Deployment

```bash
cd lab-05-network-security
./scripts/deploy.sh
```

## Testing

```bash
./scripts/test.sh
```

## Cost

~$15/month for EC2 instances
Security Groups and NACLs are FREE

## Cleanup

```bash
./scripts/cleanup.sh
```

## Practice Questions

See exam-questions/questions.md for 10 SAA-C03 practice questions.
