# DevOps Take-Home Assignment – Proof of Concept

## Overview
This repository contains a Proof of Concept (POC) AWS infrastructure designed
to demonstrate secure network segmentation and access control in accordance
with **PCI DSS requirements 1.3.1 and 1.3.2**.

The environment is provisioned using **Terraform** and follows a layered
architecture that prevents direct public access to Cardholder Data
Environment (CDE) systems.

---

## Objective
The objective of this POC is to:

- Prevent direct public access to CDE resources
- Restrict inbound and outbound traffic using least-privilege principles
- Demonstrate how Terraform can be used to build an auditable, repeatable
  security-focused network architecture

---

## Architecture Summary

### Network Layers
- **DMZ (Public Subnets)**
  - Internet-facing Application Load Balancer (ALB)
- **CDE (Private Subnets)**
  - Application EC2 instance
  - Database EC2 instance (MySQL)

### Traffic Flow

Internet
|
v
[ Application Load Balancer ]
|
v
[ Application EC2 ]
|
v
[ Database EC2 ]


There is no direct network path from the Internet to CDE systems.

---

## PCI DSS Alignment

### Requirement 1.3.1 – Inbound Traffic Restriction
- No public IP addresses assigned to application or database instances
- Application traffic allowed only from the ALB
- Database traffic allowed only from the application layer
- No inbound `0.0.0.0/0` rules on CDE security groups

### Requirement 1.3.2 – Outbound Traffic Restriction
- CDE systems reside in private subnets
- Outbound Internet traffic is routed through a NAT Gateway
- Database outbound traffic is restricted to internal communication only
- In production, outbound dependencies would be handled via baked AMIs or
  controlled egress filtering
  Application dependencies and third-party packages required during instance
startup would typically be installed via user-data. To minimize outbound
traffic and align with PCI DSS requirements, production environments would
use baked AMIs with all dependencies pre-installed.

Outbound HTTPS communication to approved external services (e.g. secureweb.com)
would be tightly controlled using egress filtering or proxy services.
Inbound access is restricted to a finite list of approved source IP addresses.


Detailed evidence and control mapping is provided in `audit_report.md`.

---

## Terraform Structure

devops-task/
├── terraform/
│ ├── main.tf
│ ├── providers.tf
│ ├── variables.tf
│ ├── outputs.tf
│ ├── modules/
│ │ ├── network/
│ │ ├── security/
│ │ ├── alb/
│ │ └── compute/
├── README.md
├── audit_report.md
└── diagram.png


---

## How to Run

### Requirements
- Terraform >= 1.5
- AWS credentials (optional – for planning only)

### Steps
```bash
cd terraform
terraform init
terraform validate
terraform plan

Note: Applying the infrastructure is not required for this POC.
The Terraform configuration is designed to be reviewed without
incurring cloud costs.

Expected Outputs

After a successful Terraform plan or apply:

VPC with public (DMZ) and private (CDE) subnets

Internet-facing Application Load Balancer

Application and database EC2 instances in private subnets

Security groups enforcing strict inbound and outbound access rules

Terraform outputs including VPC ID, subnet IDs, and ALB DNS name

Assumptions & Limitations

This is a Proof of Concept, not a production deployment

MySQL and application services are not fully configured

TLS termination, WAF, logging retention, and monitoring would be enhanced
for production use

Application dependencies would be pre-installed using baked AMIs in
production to minimize outbound network requirements

Clean Up
If resources are applied, they can be removed using:
terraform destroy

## Architecture Diagram

                           ┌───────────────┐
                           │   Internet    │
                           └───────┬───────┘
                                   │
                                   │ HTTPS (443)
                                   ▼
        ┌─────────────────────────────────────────┐
        │   Application Load Balancer (ALB)       │
        │   DMZ / Public Subnet                   │
        │   Internet-facing                       │
        └───────────────────┬─────────────────────┘
                            │
                            │ App traffic only
                            ▼
        ┌─────────────────────────────────────────┐
        │   Application EC2 Instance              │
        │   Private Subnet (CDE)                  │
        │   ❌ No Public IP                       │
        └───────────────────┬─────────────────────┘
                            │
                            │ MySQL (3306)
                            ▼
        ┌─────────────────────────────────────────┐
        │   Database EC2 (MySQL)                  │
        │   Private Subnet (CDE)                  │
        │   ❌ No Public IP                       │
        └─────────────────────────────────────────┘


        Outbound Only (No Inbound)
        ─────────────────────────
        ┌─────────────────────────────────────────┐
        │   NAT Gateway                           │
        │   Public Subnet                         │
        │   ✅ Outbound Internet Access           │
        │   ❌ No Inbound to CDE                  │
        └─────────────────────────────────────────┘

        Application EC2  ───────▶  NAT Gateway
        (Outbound only)

The diagram (`diagram.png`) illustrates the secure network segmentation used
in this Proof of Concept.

- The **Application Load Balancer** is deployed in public subnets and represents
  the only Internet-facing entry point (DMZ).
- **Application** and **Database** instances are deployed in private subnets
  forming the Cardholder Data Environment (CDE).
- There is **no direct network path** from the Internet to CDE systems.
- Inbound traffic is strictly controlled using security groups.
- Outbound traffic from the CDE flows only through a NAT Gateway and is
  restricted by design.

This layered approach ensures compliance with PCI DSS requirements 1.3.1
and 1.3.2.

Conclusion

This POC demonstrates a secure AWS network design that prevents direct public
access to CDE systems, enforces least-privilege network controls, and aligns
with PCI DSS 1.3.1 and 1.3.2 requirements using Infrastructure as Code.

---