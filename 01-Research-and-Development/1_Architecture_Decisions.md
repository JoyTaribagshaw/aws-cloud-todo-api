# Architecture Decisions

This document outlines the primary architectural choices made during the development of the Cloud-Based REST API To-Do Application (Phase 2), alongside the reasoning behind these decisions.

## 1. Serverless Compute (AWS Lambda)
- **Decision:** Use AWS Lambda over traditional EC2 instances or containerized services (ECS/EKS).
- **Reasoning:** A serverless approach eliminates the need to manage infrastructure provisioning, OS patching, and capacity planning. Furthermore, it scales automatically to match incoming REST API traffic and follows a pay-as-you-go pricing model, making it highly cost-effective for inconsistent or bursty workloads like a To-Do API.

## 2. Relational Database (Amazon RDS for MySQL)
- **Decision:** Use a relational database (MySQL 8.0 on Amazon RDS) rather than a NoSQL solution like DynamoDB.
- **Reasoning:** Based on the assignment requirements and tutor recommendations, a relational database was chosen to enforce data integrity for tasks. The structured schema ensures that components such as `title`, `description`, and `status` remain strongly typed.

## 3. Network Isolation (AWS VPC)
- **Decision:** Deploy the RDS database in a Private Subnet within a Virtual Private Cloud (VPC).
- **Reasoning:** Security is a paramount concern for cloud applications. By placing the database in a private subnet, it has no route to the internet and cannot be accessed publicly. The AWS Lambda function is configured to run securely within the VPC, facilitating internal communication to the RDS instance via designated security groups.

## 4. API Gateway (REST API)
- **Decision:** Utilize Amazon API Gateway to construct a RESTful front door for the application.
- **Reasoning:** API Gateway provides out-of-the-box support for RESTful endpoints mapping. It seamlessly integrates with Lambda (via proxy integration) to securely route inbound HTTP requests while providing mechanisms for throttling, metrics, and future authentication (e.g., Cognito integration).

## 5. Infrastructure as Code (Terraform)
- **Decision:** Provision all AWS resources leveraging HashiCorp Terraform.
- **Reasoning:** Infrastructure as Code (IaC) allows for reproducible, version-controlled architecture. It ensures that environments can be easily spun up or torn down without manual UI steps via the AWS Management Console, fulfilling the best practices of modern cloud operations.
