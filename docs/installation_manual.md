# Installation and Deployment Manual
## Project: Cloud-Based To-Do API
**Author:** Joy Tari-Bagshaw  
**Course:** Cloud Programming (DLBSEPCP01_E)

---

## 1. Prerequisites
Before starting the installation, ensure that the following tools are installed on your local machine:
- **AWS CLI:** [Download and Install](https://aws.amazon.com/cli/).
- **Terraform (v1.5.0+):** [Download and Install](https://developer.hashicorp.com/terraform/downloads).
- **Node.js (v18.x):** [Download and Install](https://nodejs.org/).
- **GNU Make (Optional):** Highly recommended for automation.

---

## 2. Environment Configuration
Verify that your AWS CLI is configured with an IAM user that has **Administrative** permissions:
```bash
# Configure AWS CLI
aws configure
```
*Enter your AWS Access Key, Secret Key, and set the default region to `us-east-1`.*

---

## 3. Deployment Steps

### Option A: Automated (Recommended)
This method uses the included `Makefile` to automate all repetitive tasks (dependency installation, zipping, and provisioning).

1.  **Initialize the project:**
    ```bash
    make init
    ```
2.  **Deploy the infrastructure:**
    ```bash
    make deploy
    ```
    *Wait for the process to complete. The terminal will output the final `api_url`.*

---

### Option B: Manual (Traditional)
Follow these steps if you prefer to run commands individually or do not have `make` installed.

1.  **Install Node.js Backend Dependencies:**
    ```bash
    cd src
    npm install --production
    ```
2.  **Initialize Terraform:**
    ```bash
    cd ../terraform
    terraform init
    ```
3.  **Deploy Resources:**
    ```bash
    terraform apply -auto-approve
    ```
    *Note the `api_url` provided in the Terraform outputs at the end.*

---

## 4. Verification and Testing
To ensure the API is fully functional, run the provided integration test script. Pass the `api_url` from the previous step as an argument.

```bash
# Make the script executable
chmod +x test_api.sh

# Run the test suite
./test_api.sh <YOUR_API_URL_HERE>
```

### Expected Output
The script will perform the following actions:
1.  **Create** a test task (POST).
2.  **List** all tasks (GET).
3.  **Fetch** details of the created task (GET).
4.  **Update** the status of the task (PUT).
5.  **Delete** the test task (DELETE).
6.  Display a final **Empty List** to confirm success.

---

## 5. Security and Cleanup
### 5.1 Monitoring
You can monitor logs for the API by accessing the **CloudWatch Logs** console and searching for the `/aws/lambda/todo-api` log group.

### 5.2 Destroy Resources
To avoid incurring unnecessary AWS costs, destroy the infrastructure when finished with the evaluation.

**Automated:**
```bash
make clean
```
**Manual:**
```bash
cd terraform
terraform destroy -auto-approve
```

---

## 6. API Reference Summary
- **Endpoint URL:** Provided by Terraform output.
- **Content-Type:** `application/json`
- **Resource Path:** Root `/` (e.g., `https://xxxx.execute-api.us-east-1.amazonaws.com/prod`)

| Method | Body Example | Description |
| :--- | :--- | :--- |
| `GET` | N/A | Returns all tasks. |
| `POST` | `{"title": "...", "description": "..."}` | Creates a task. |
| `GET` | `/{id}` | Returns a single task. |
| `PUT` | `{"title": "...", "status": "completed"}` | Updates a task. |
| `DELETE` | `/{id}` | Deletes a task. |
