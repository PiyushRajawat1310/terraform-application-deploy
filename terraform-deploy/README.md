# Terraform AWS Strapi Deployment (Private EC2 + ALB)

## 📌 Project Overview

This project demonstrates deploying a **Dockerized Strapi application** on AWS using **Terraform**, following **production-grade networking and security practices**.

The application runs on a **private EC2 instance** and is accessed through an **Application Load Balancer (ALB)** placed in public subnets.

---

## 🏗️ Architecture

── environments
│   └── dev
│       ├── backend.tf
│       ├── main.tf
│       ├── terraform-strapi-key-new.pem
│       ├── terraform.tfvars
│       └── variables.tf
├── modules
│   ├── alb
│   │   ├── main.tf
│   │   ├── outputs
│   │   ├── outputs.tf
│   │   └── variables.tf
│   ├── compute
│   │   ├── main.tf
│   │   ├── outputs.tf
│   │   ├── userdata.sh
│   │   ├── variables.tf
│   │   └── varibles.tf
│   ├── security
│   │   ├── main.tf
│   │   ├── outputs.tf
│   │   └── variables.tf
│   └── vpc
│       ├── main.tf
│       ├── outputs.tf
│       └── variables.tf
├── provider.tf
├── README.md
└── version.tf



---

## 🔐 Security Design

### Application Load Balancer (ALB)
- Deployed in **public subnets**
- Allows inbound **HTTP (80)** from the internet
- Forwards traffic to EC2

### EC2 Instance
- Deployed in **private subnet**
- No public IP
- Accepts traffic **only from ALB Security Group**
- No direct internet access

### Security Group Rules
- ALB SG → Internet on port `80`
- EC2 SG → ALB SG on port `80`
- Strapi (`1337`) is **never publicly exposed**

---

## 🚫 Why SSH Was Not Possible

The EC2 instance is intentionally placed in a **private subnet** without a public IP.

This means:
- Direct SSH from a local machine is **not possible**
- This is **correct behavior for production systems**

---

## 🧠 Problems Faced During Implementation

### 1. ALB Target in `Unused` State
**Cause:**  
EC2 instance was launched in an Availability Zone not enabled on the ALB.

**Resolution:**  
Explicitly defined Availability Zones for public and private subnets.

---

### 2. ALB Target in `Unhealthy (Request timed out)` State
**Cause:**  
ALB health checks were hitting **Strapi directly on port 1337**.

Strapi:
- Has slow startup
- Builds admin UI on first run
- Is not suitable for direct ALB health checks

---

### 3. Port Mismatch Between ALB and EC2
**Cause:**  
ALB was sending traffic on port `80`, but EC2 Security Group allowed only `1337`.

**Resolution:**  
Introduced **NGINX reverse proxy** on EC2 port `80`.

---

### 4. Terraform Could Not Delete Security Groups
**Cause:**  
AWS does not allow deletion of security groups attached to:
- EC2 instances
- Load balancers

**Resolution:**  
Forced EC2 recreation using:
```bash
terraform apply -replace="module.compute.aws_instance.this"
5. Lack of Observability (Root Limitation)

Even after fixing:

VPC

Subnets

NAT Gateway

ALB

Target Groups

Security Groups

User data

The ALB target still showed Unhealthy.

Reason:
There was no visibility into the private EC2 instance:

No SSH

No logs

No curl checks

No container inspection
