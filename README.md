# Cloud-Based REST API To-Do Application (Phase 2)
Author: Joy Tari-Bagshaw | Course: Cloud Programming (DLBSEPCP01_E)

This project implements a serverless, scalable REST API for managing tasks. It leverages AWS Cloud Native services and is fully provisioned using Terraform (Infrastructure as Code).

---

## 🏗 Architecture Overview
The system follows a modern serverless architecture to ensure high availability, security, and minimal operational overhead.

1.  **API Gateway**: Acts as the entry point, providing a RESTful interface and routing HTTP requests to the compute layer.
2.  **AWS Lambda**: Executes the business logic (CRUD operations) in a stateless environment.
3.  **Amazon RDS (MySQL)**: A managed relational database service used for persistent task storage, following tutor recommendations.
4.  **VPC (Virtual Private Cloud)**: Isolates the database and compute resources within private subnets to prevent unauthorized public access.
5.  **IAM (Identity & Access Management)**: Enforces the principle of least privilege for service interactions.

### Infrastructure Diagram
```text
+-----------------+
|      User       |
|  (Postman/App)  |
+--------+--------+
         | (HTTP/REST)
         v
+--------+--------+      +------------------------------------------+
|  API Gateway    |      |                  VPC                     |
+--------+--------+      |  +-------------------+                   |
         | (Trigger)     |  |   Public Subnet   |                   |
         v               |  |  (Entry Points)   |                   |
+--------+--------+      |  +---------+---------+                   |
|  AWS Lambda     +<-----+------------+                             |
| (CRUD Logic)    |      |            | (Internal Traffic)          |
+--------+--------+      |            v                             |
         | (SQL)         |  +-------------------+                   |
         +-------------->+  |   Private Subnet  |                   |
                         |  |  (RDS Instance)   |                   |
                         |  +-------------------+                   |
                         +------------------------------------------+
```

---

## 🛠 Component Breakdown

### Infrastructure (Terraform)
The infrastructure is modularized for replicability:
- **vpc.tf**: Provisions the network backbone (Subnets, Gateways, Route Tables).
- **rds.tf**: Configures the MySQL 8.0 instance with a DB Subnet Group.
- **lambda.tf**: Packages the Node.js code and defines VPC connection settings.
- **api_gateway.tf**: Maps HTTP methods to Lambda triggers and defines the deployment stage.
- **iam.tf**: Defines execution roles for Lambda with VPC and CloudWatch permissions.

### Backend logic (Node.js)
- Uses `mysql2/promise` for asynchronous database operations.
- Implements a connection pool to manage RDS connections efficiently.
- Automatically handles table schema creation during the first initialization.

---

## 🚀 Quick Start (Automated)
To deploy the entire project in one step (requires `make` and prerequisites below):

```bash
make init     # Install dependencies & init Terraform
make deploy   # Package and Provision the AWS infrastructure
make test     # Run CRUD integration tests
```

---

## 🛠 Component Breakdown

### Prerequisites
- [AWS CLI](https://aws.amazon.com/cli/) configured with Admin permissions.
- [Terraform](https://www.terraform.io/) installed.
- [Node.js](https://nodejs.org/) (v18.x recommended).

### Steps
1.  **Initialize Backend Dependencies**:
    ```bash
    cd src
    npm install
    ```
2.  **Deploy Infrastructure**:
    ```bash
    cd ../terraform
    terraform init
    terraform apply
    ```
    *Type `yes` when prompted. Note the `api_url` output.*

3.  **Verify Deployment**:
    ```bash
    cd ..
    ./test_api.sh <YOUR_API_URL>
    ```

---

## 📝 API Endpoints Documentation

| Method | Endpoint | Description | Body Example |
| :--- | :--- | :--- | :--- |
| `GET` | `/tasks` | List all tasks | N/A |
| `POST` | `/tasks` | Create a new task | `{"title": "Do laundry", "description": "Important"}` |
| `GET` | `/tasks/{id}` | Get task details | N/A |
| `PUT` | `/tasks/{id}` | Update task/status | `{"title": "...", "status": "completed"}` |
| `DELETE` | `/tasks/{id}` | Delete a task | N/A |

---

## 🔐 Security & Maintenance

- **Network Isolation**: The RDS instance is situated in a private subnet with no public IP.
- **Security Groups**: Lambda is only allowed to communicate with RDS on port 3306; all other traffic is blocked.
- **Managed Backups**: RDS handles automated snapshots and patching.
- **Scalability**: Lambda and API Gateway scale automatically based on traffic volume.

### Future Improvements
- [ ] Implement Cognito for User Authentication.
- [ ] Use AWS Secrets Manager for database credentials.
- [ ] Add unit tests for the Lambda handler.
