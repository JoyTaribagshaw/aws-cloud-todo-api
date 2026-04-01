# Infrastructure as Code (IaC) Documentation
## Project: Cloud-Based To-Do API
**Author:** Joy Tari-Bagshaw  
**Course:** Cloud Programming (DLBSEPCP01_E)

---

## 1. Executive Summary
This document provides a detailed technical overview of the automated infrastructure provisioned for the Cloud To-Do API. By utilizing **Terraform**, the project implements a "Cloud Native" architecture on AWS, ensuring that the environment is reproducible, version-controlled, and follows industry best practices for security and scalability.

## 2. Architectural Overview
The infrastructure is designed as a serverless REST API backed by a managed relational database.

### 2.1 Services Used
- **VPC (Virtual Private Cloud):** Network isolation.
- **API Gateway:** HTTP endpoint management.
- **AWS Lambda:** Serverless execution of Node.js business logic.
- **Amazon RDS (MySQL):** Persistent data storage.
- **IAM (Identity & Access Management):** Security roles and permissions.

### 2.2 Infrastructure Diagram
```text
+-----------------------------------------------------------------------+
|                         AWS Region (us-east-1)                        |
|                                                                       |
|  +-----------------+          +------------------------------------+  |
|  |  API Gateway    |          |            Main VPC                |  |
|  | (REST Interface)|          |                                    |  |
|  +--------+--------+          |  +------------------------------+  |  |
|           |                   |  |      Private Subnets         |  |  |
|           v                   |  |                              |  |  |
|  +--------+--------+          |  |  +----------+   +----------+  |  |  |
|  |  AWS Lambda     +----------+->+  | Lambda   |   | RDS Instance|  |  |  |
|  | (CRUD Logic)    |          |  |  | (ENI)    +-->+ (MySQL)     |  |  |  |
|  +-----------------+          |  |  +----------+   +----------+  |  |  |
|                               |  +------------------------------+  |  |
|                               +------------------------------------+  |
+-----------------------------------------------------------------------+
```

---

## 3. Detailed Component Breakdown

### 3.1 Network Design (`vpc.tf`)
The network is the foundation of the project, providing isolation and structured routing.
- **CIDR Block:** `10.0.0.0/16`
- **Subnets:**
    - **Public Subnets (2):** Used for Internet Gateway access (though Lambda/RDS are kept private).
    - **Private Subnets (2):** Distributed across two Availability Zones for high availability of the RDS cluster.
- **Internet Gateway:** Enables outbound communication for public resources if needed in the future.

### 3.2 Compute Layer (`lambda.tf`)
The backend logic is executed via AWS Lambda, which scales automatically.
- **Runtime:** Node.js 18.x
- **VPC Integration:** The function is situated inside the private subnets to allow direct communication with the RDS instance without exposing data to the public internet.
- **Environment Variables:** Credentials and database endpoints are injected dynamically via Terraform from the RDS outputs.

### 3.3 Storage Layer (`rds.tf`)
A managed MySQL 8.0 database provides reliable storage.
- **Instance Class:** `db.t3.micro` (Free Tier eligible).
- **Isolation:** Placed in a `DB Subnet Group` spanning private subnets only.
- **Persistence:** Configured with 20GB of General Purpose SSD (gp2) storage.

### 3.4 Security & IAM (`iam.tf`, `security_groups.tf`)
Security follows the **Principle of Least Privilege**.
- **IAM Execution Role:** Grants Lambda only the permissions needed to log to CloudWatch and create Network Interfaces (ENIs) for VPC access.
- **Security Groups:**
    - **Lambda SG:** Allows all outbound traffic but no inbound traffic.
    - **RDS SG:** **Critical Security Control** - Strictly allows inbound traffic only on port 3306 from the Lambda Security Group ID. No other access is permitted.

---

## 4. Automation Strategy
The project uses a tiered automation approach to ensure "One-Click" deployments.

### 4.1 Terraform Lifecycle
1.  **`terraform init`**: Downloads providers (AWS) and initializes the backend.
2.  **`terraform plan`**: Generates an execution plan for review.
3.  **`terraform apply`**: Executes the API calls to provision the 12+ resources across AWS.

### 4.2 Makefile Integration
A `Makefile` simplifies the process for non-Terraform experts:
- `make init`: Installs Node.js dependencies and initializes Terraform.
- `make deploy`: Packages the Lambda source code and runs Terraform apply in a single command.

---

## 5. Conclusion
This IaC implementation ensures that the Cloud To-Do application is not just a collection of code, but a robust, architected system. The use of Terraform guarantees that the environment can be torn down and rebuilt in minutes, with identical configurations every time.
