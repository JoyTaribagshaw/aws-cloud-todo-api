# Research & Reference Materials

The development of the Cloud-Based REST API To-Do Application was heavily guided by established best practices for Serverless API design, database networking, and Infrastructure as Code. Below are the key resources and articles consulted during the project.

## 1. AWS Serverless Patterns
Modern applications built natively on AWS often leverage API Gateway and AWS Lambda to provide a RESTful interface.
- **Reference Document:** [Serverless Applications with AWS Lambda and API Gateway](https://aws.amazon.com/serverless/)
- **Application to Project:** Understanding event payloads between API Gateway and Lambda in proxy integrations, allowing parsing of request bodies, query string parameters, and appropriate HTTP response formations.

## 2. Using Relational Databases with Lambda
Integrating Amazon RDS with Lambda requires specific connection management, particularly to prevent connection pooling limits from exhausting database resources on high concurrency invocations.
- **Reference Document:** [Best practices for working with AWS Lambda functions](https://docs.aws.amazon.com/lambda/latest/dg/best-practices.html)
- **Application to Project:** Implemented the `mysql2/promise` connection pool in Node.js instead of a single connection instance. Also, managed database schema execution automatically on first instantiation.

## 3. Infrastructure as Code (Terraform)
Applying IaC principles ensures reproducibility of the complex network of VPC components (Route Tables, Subnets, Internet Gateways) and accurate permission assignments via IAM.
- **Reference Document:** [HashiCorp Terraform AWS Provider Documentation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- **Application to Project:** Used Terraform to link API Gateway deployments mapping directly to the `aws_lambda_function.invoke_arn` and applied resource-based policies using `aws_lambda_permission` to allow API Gateway to trigger the function.

## 4. Virtual Private Cloud (VPC) Networking
Managing Subnet configuration for RDS while securely routing traffic.
- **Reference Document:** [VPC with Public and Private Subnets (NAT)](https://docs.aws.amazon.com/vpc/latest/userguide/VPC_Scenario2.html)
- **Application to Project:** Securing the database by putting the RDS instance in a DB subnet group comprising of private subnets. Added VPC configuration settings to the Lambda function and defined exact security group ingress/egress rules to restrict traffic exclusively to port `3306`.

## 5. Security and Least Privilege (AWS IAM)
IAM execution roles define exactly what permissions the compute environment possesses.
- **Reference Document:** [Security best practices in IAM](https://docs.aws.amazon.com/IAM/latest/UserGuide/best-practices.html)
- **Application to Project:** Ensuring the Lambda execution role retains ONLY the `AWSLambdaBasicExecutionRole` and `AWSLambdaVPCAccessExecutionRole` managed policies without exposing unintended privileges.
