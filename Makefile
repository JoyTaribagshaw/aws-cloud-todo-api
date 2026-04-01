# Cloud To-Do API - Automation Makefile

.PHONY: all init deploy test clean help

# Variables
TERRAFORM_DIR = terraform
SRC_DIR = src

all: help

help:
	@echo "Cloud To-Do API Automation"
	@echo "--------------------------"
	@echo "Usage:"
	@echo "  make init    - Install Node.js dependencies and initialize Terraform"
	@echo "  make deploy  - Package Lambda and deploy infrastructure"
	@echo "  make test    - Run API integration tests"
	@echo "  make clean   - Destroy infrastructure and remove local artifacts"

init:
	@echo "Installing backend dependencies..."
	cd $(SRC_DIR) && npm install --production
	@echo "Initializing Terraform..."
	cd $(TERRAFORM_DIR) && terraform init

deploy:
	@echo "Processing Lambda package..."
	# No explicit zipping needed as Terraform's archive_file data source handles it
	# but we ensure dependencies are present
	cd $(SRC_DIR) && [ -d node_modules ] || npm install --production
	@echo "Deploying infrastructure..."
	cd $(TERRAFORM_DIR) && terraform apply -auto-approve
	@echo "Deployment complete."
	@echo "API URL: $$(cd $(TERRAFORM_DIR) && terraform output -raw api_url)"

test:
	@echo "Running integration tests..."
	@API_URL=$$(cd $(TERRAFORM_DIR) && terraform output -raw api_url); \
	if [ -z "$$API_URL" ]; then \
		echo "Error: API URL not found. Did you run 'make deploy'?"; \
		exit 1; \
	fi; \
	./test_api.sh $$API_URL

clean:
	@echo "Destroying infrastructure..."
	cd $(TERRAFORM_DIR) && terraform destroy -auto-approve
	@echo "Cleaning up local files..."
	rm -rf $(SRC_DIR)/node_modules
	rm -f $(TERRAFORM_DIR)/lambda.zip
	rm -rf $(TERRAFORM_DIR)/.terraform
