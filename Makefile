.PHONY: init plan apply destroy output help
.DEFAULT_GOAL := help

BLUE  := \033[0;34m
GREEN := \033[0;32m
NC    := \033[0m

help: ## Show this help message
	@echo "$(BLUE)Connectivity Link Terraform$(NC)"
	@echo ""
	@echo "$(GREEN)Usage:$(NC)"
	@echo "  make init      Initialize Terraform backend and providers"
	@echo "  make plan      Plan infrastructure changes"
	@echo "  make apply     Apply infrastructure changes"
	@echo "  make destroy   Destroy all resources"
	@echo "  make output    Show Terraform outputs"
	@echo ""
	@echo "$(GREEN)Prerequisites:$(NC)"
	@echo "  1. Copy terraform.tfvars.example to terraform.tfvars"
	@echo "  2. Fill in domain, spoke OIDC endpoints, and cert-manager role names"
	@echo "  3. Ensure AWS credentials are configured"
	@echo ""
	@echo "$(GREEN)After apply:$(NC)"
	@echo "  1. Delegate NS records from parent domain (see: make output)"
	@echo "  2. Update AWS Secrets Manager secret with real Kuadrant Route 53 credentials"
	@echo "  3. Copy output values into spoke infrastructure.yaml files"

init: ## Initialize Terraform
	@echo "$(BLUE)Initializing Terraform...$(NC)"
	terraform init
	@echo "$(GREEN)Initialized$(NC)"

plan: init ## Plan changes
	terraform plan

apply: init ## Apply changes
	terraform apply

destroy: init ## Destroy all resources
	terraform destroy

output: ## Show outputs (zone ID, nameservers, role ARNs)
	@terraform output
