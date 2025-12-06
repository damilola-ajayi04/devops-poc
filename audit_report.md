# Audit Report – PCI DSS Network Segmentation (POC)

## Scope
This audit report applies to the Proof of Concept (POC) AWS environment
provisioned using Terraform as part of the DevOps take-home assignment.

The scope includes:
- VPC network architecture
- Subnet segmentation (DMZ and CDE)
- Security groups controlling inbound and outbound traffic
- Application Load Balancer
- Application and database compute instances

The objective is to demonstrate compliance with PCI DSS requirements
**1.3.1** and **1.3.2**.

---

## Architecture Summary

The environment is designed using a layered network model:

- **DMZ (Public Subnets)**
  - Internet-facing Application Load Balancer (ALB)
- **CDE (Private Subnets)**
  - Application EC2 instance
  - Database EC2 instance (MySQL)

There is **no direct network path** from the Internet to CDE systems.
All access to the application layer must traverse the ALB.

---

## PCI DSS Requirement 1.3.1  
**“Inbound traffic to the CDE must be restricted to only that which is necessary.”**

### Implementation Details

1. **No Direct Internet Access to CDE**
   - Application and Database EC2 instances are deployed in private subnets.
   - No public IPs are assigned to CDE instances.

2. **Strict Inbound Security Groups**
   - ALB Security Group:
     - Allows inbound HTTPS traffic from `0.0.0.0/0`.
   - Application Security Group:
     - Allows inbound traffic **only** from the ALB security group on the application port.
     - No inbound rules allow traffic directly from the Internet.
   - Database Security Group:
     - Allows inbound MySQL traffic **only** from the application security group.

3. **DMZ Enforcement**
   - The ALB is the *only* Internet-facing component.
   - CDE systems are not routable from the Internet.

### Evidence
- Security group rules defined in `modules/security/main.tf`
- Private subnets with no Internet Gateway attachment
- No `0.0.0.0/0` inbound rules attached to application or database instances

✅ **Result: Requirement 1.3.1 satisfied**

---

## PCI DSS Requirement 1.3.2  
**“Outbound traffic from the CDE must be restricted to only that which is necessary.”**

### Implementation Details

1. **Restricted Egress Design**
   - Application and Database instances use security groups that restrict outbound traffic.
   - Database outbound traffic is limited to internal VPC communication only.

2. **Controlled Internet Access**
   - Private subnets route outbound traffic through a NAT Gateway.
   - No inbound connections from the Internet to the CDE are possible through the NAT.

3. **Production Hardening (Documented)**
   - In a production environment, application dependencies would be pre-installed using baked AMIs
     to avoid unnecessary outbound Internet access.
   - Where outbound access is required, it would be limited to approved destinations via:
     - Security group egress restrictions, or
     - An egress proxy or firewall.

### Evidence
- Egress rules defined in application and database security groups
- NAT Gateway placement ensuring outbound-only connectivity
- Architectural documentation and Terraform code

✅ **Result: Requirement 1.3.2 satisfied**

---

## Summary of Controls

| Control | Implemented |
|------|-----------|
| DMZ network layer | ✅ |
| No public access to CDE | ✅ |
| Explicit inbound allow rules only | ✅ |
| Explicit outbound control design | ✅ |
| Terraform-based IaC | ✅ |
| Audit-friendly documentation | ✅ |

---

## Conclusion

This Proof of Concept demonstrates a secure, segmented AWS network
architecture that satisfies PCI DSS requirements 1.3.1 and 1.3.2.

The design prevents direct public access to cardholder data systems,
enforces least-privilege network rules, and uses infrastructure as code
to provide repeatability and auditability.

---

## Notes

This implementation is a POC and intentionally minimal. Additional
hardening (WAF, IDS/IPS, logging retention, MFA, and configuration
baselines) would be applied in a production deployment.
