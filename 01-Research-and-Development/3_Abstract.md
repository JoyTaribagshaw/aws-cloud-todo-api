# Project Abstract: Cloud-Based To-Do REST API

## Solution Content and Concept
This project implements a secure, scalable, and serverless REST API for managing a To-Do list. The solution is built exclusively using AWS Cloud Native services, ensuring high availability and cost-efficiency. By utilizing **Amazon API Gateway** for request routing, **AWS Lambda** for event-driven compute, and **Amazon RDS (MySQL)** for structured data storage, the architecture eliminates the need for manual server provisioning and management. Security is a core component, with all resources isolated within a custom **Virtual Private Cloud (VPC)** and database access restricted to private subnets.

## Technical Approach (The Making Of)

The development was divided into three primary technical phases:

1.  **Infrastructure as Code (IaC) Foundation**: Using **Terraform**, I modularized the infrastructure components. Network isolation was achieved by defining public and private subnets, with NAT gateways for Lambda egress. Security Groups were strictly defined to allow traffic only on the MySQL port (3306) between the Lambda and RDS.
2.  **Serverless Logic Implementation**: The backend was developed in **Node.js 18.x**. A challenge addressed in this phase was efficient database connection management; I implemented a connection pool using the `mysql2/promise` library to prevent Lambda execution limits from being exhausted by too many open connections.
3.  **Automation & Portability**: To address feedback regarding ease of use, I implemented a **Makefile** orchestration layer. This automates dependency installation, environment packaging, and infrastructure deployment. This ensures that any user with AWS access can deploy the entire stack with a single command (`make deploy`), abstracting the underlying complexity of manual zipping and multi-step CLI commands.

## Final Result
The final deliverable is a fully automated Cloud To-Do API that provides a production-ready environment for task management, demonstrating best practices in cloud architecture, security isolation, and developer experience (DevEx).
