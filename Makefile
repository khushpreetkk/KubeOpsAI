# KubeOpsAI Makefile
# Common commands for development and deployment

.PHONY: help install setup build test lint clean deploy destroy

# Default target
.DEFAULT_GOAL := help

# Colors for output
BLUE := \033[0;34m
GREEN := \033[0;32m
YELLOW := \033[0;33m
RED := \033[0;31m
NC := \033[0m # No Color

help: ## Show this help message
	@echo "$(BLUE)KubeOpsAI - Available Commands$(NC)"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "$(GREEN)%-20s$(NC) %s\n", $$1, $$2}'

# Installation & Setup
install: ## Install all required tools
	@echo "$(BLUE)Installing required tools...$(NC)"
	./scripts/setup/install-tools.sh

setup: ## Complete project setup (cluster + observability + platform)
	@echo "$(BLUE)Setting up KubeOpsAI...$(NC)"
	./scripts/setup/bootstrap.sh

setup-cluster: ## Create k3d cluster
	@echo "$(BLUE)Creating k3d cluster...$(NC)"
	./scripts/setup/create-cluster.sh

# Development
dev: ## Start local development environment
	@echo "$(BLUE)Starting development environment...$(NC)"
	docker-compose up -d

dev-down: ## Stop local development environment
	@echo "$(YELLOW)Stopping development environment...$(NC)"
	docker-compose down

# Building
build-all: ## Build all Docker images
	@echo "$(BLUE)Building all Docker images...$(NC)"
	./scripts/ci/build-images.sh

build-detector: ## Build incident detector image
	@echo "$(BLUE)Building incident detector...$(NC)"
	docker build -t kubeopsai/incident-detector:latest ./apps/incident-detector

build-analyzer: ## Build AI analyzer image
	@echo "$(BLUE)Building AI analyzer...$(NC)"
	docker build -t kubeopsai/ai-analyzer:latest ./apps/ai-analyzer

build-executor: ## Build remediation executor image
	@echo "$(BLUE)Building remediation executor...$(NC)"
	docker build -t kubeopsai/remediation-executor:latest ./apps/remediation-executor

# Testing
test: ## Run all tests
	@echo "$(BLUE)Running all tests...$(NC)"
	./scripts/ci/run-tests.sh

test-unit: ## Run unit tests
	@echo "$(BLUE)Running unit tests...$(NC)"
	pytest tests/unit -v --cov=apps --cov-report=html

test-integration: ## Run integration tests
	@echo "$(BLUE)Running integration tests...$(NC)"
	pytest tests/integration -v

test-e2e: ## Run end-to-end tests
	@echo "$(BLUE)Running E2E tests...$(NC)"
	pytest tests/e2e -v

# Code Quality
lint: ## Run linters
	@echo "$(BLUE)Running linters...$(NC)"
	black apps/ --check
	pylint apps/
	mypy apps/
	flake8 apps/

format: ## Format code
	@echo "$(BLUE)Formatting code...$(NC)"
	black apps/
	isort apps/

security-scan: ## Run security scans
	@echo "$(BLUE)Running security scans...$(NC)"
	./scripts/ci/security-scan.sh

# Terraform
tf-init: ## Initialize Terraform
	@echo "$(BLUE)Initializing Terraform...$(NC)"
	./scripts/terraform/init.sh local

tf-plan: ## Run Terraform plan
	@echo "$(BLUE)Running Terraform plan...$(NC)"
	./scripts/terraform/plan.sh local

tf-apply: ## Apply Terraform changes
	@echo "$(BLUE)Applying Terraform changes...$(NC)"
	./scripts/terraform/apply.sh local

tf-destroy: ## Destroy Terraform infrastructure
	@echo "$(RED)Destroying Terraform infrastructure...$(NC)"
	cd infrastructure/terraform/environments/local && terraform destroy

# Helm
helm-lint: ## Lint Helm charts
	@echo "$(BLUE)Linting Helm charts...$(NC)"
	helm lint infrastructure/helm/kubeopsai

helm-template: ## Render Helm templates
	@echo "$(BLUE)Rendering Helm templates...$(NC)"
	helm template kubeopsai infrastructure/helm/kubeopsai --values infrastructure/helm/kubeopsai/values-dev.yaml

helm-package: ## Package Helm charts
	@echo "$(BLUE)Packaging Helm charts...$(NC)"
	helm package infrastructure/helm/kubeopsai

# Deployment
deploy-observability: ## Deploy observability stack
	@echo "$(BLUE)Deploying observability stack...$(NC)"
	./scripts/deploy/deploy-observability.sh

deploy-platform: ## Deploy KubeOpsAI platform
	@echo "$(BLUE)Deploying KubeOpsAI platform...$(NC)"
	./scripts/deploy/deploy-platform.sh

deploy-argocd: ## Deploy ArgoCD
	@echo "$(BLUE)Deploying ArgoCD...$(NC)"
	./scripts/deploy/deploy-argocd.sh

deploy-all: deploy-observability deploy-platform deploy-argocd ## Deploy everything

# Port Forwarding
port-forward: ## Set up port forwarding for all services
	@echo "$(BLUE)Setting up port forwarding...$(NC)"
	./scripts/utils/port-forward.sh

# Monitoring
logs: ## Aggregate logs from all services
	@echo "$(BLUE)Aggregating logs...$(NC)"
	./scripts/utils/logs.sh

status: ## Check status of all deployments
	@echo "$(BLUE)Checking deployment status...$(NC)"
	@echo "$(GREEN)Observability Stack:$(NC)"
	kubectl get pods -n monitoring
	@echo ""
	@echo "$(GREEN)KubeOpsAI Platform:$(NC)"
	kubectl get pods -n kubeopsai
	@echo ""
	@echo "$(GREEN)ArgoCD:$(NC)"
	kubectl get pods -n argocd

# Cleanup
clean: ## Clean build artifacts
	@echo "$(YELLOW)Cleaning build artifacts...$(NC)"
	find . -type d -name "__pycache__" -exec rm -rf {} +
	find . -type f -name "*.pyc" -delete
	find . -type f -name "*.pyo" -delete
	find . -type d -name "*.egg-info" -exec rm -rf {} +
	find . -type d -name ".pytest_cache" -exec rm -rf {} +
	find . -type d -name ".coverage" -exec rm -rf {} +
	find . -type d -name "htmlcov" -exec rm -rf {} +

clean-docker: ## Remove all Docker images
	@echo "$(YELLOW)Removing Docker images...$(NC)"
	docker rmi $$(docker images 'kubeopsai/*' -q) || true

destroy: ## Destroy entire environment
	@echo "$(RED)Destroying entire environment...$(NC)"
	./scripts/utils/cleanup.sh

# Documentation
docs: ## Generate documentation
	@echo "$(BLUE)Generating documentation...$(NC)"
	cd docs && mkdocs build

docs-serve: ## Serve documentation locally
	@echo "$(BLUE)Serving documentation...$(NC)"
	cd docs && mkdocs serve

# Quick Access
api: ## Open API documentation
	@echo "$(BLUE)Opening API docs...$(NC)"
	open http://localhost:8000/docs || xdg-open http://localhost:8000/docs

grafana: ## Open Grafana dashboard
	@echo "$(BLUE)Opening Grafana...$(NC)"
	open http://localhost:3000 || xdg-open http://localhost:3000

prometheus: ## Open Prometheus UI
	@echo "$(BLUE)Opening Prometheus...$(NC)"
	open http://localhost:9090 || xdg-open http://localhost:9090

argocd: ## Open ArgoCD UI
	@echo "$(BLUE)Opening ArgoCD...$(NC)"
	open https://localhost:8080 || xdg-open https://localhost:8080

# CI/CD Simulation
ci-local: ## Run CI pipeline locally
	@echo "$(BLUE)Running CI pipeline locally...$(NC)"
	make lint
	make test
	make security-scan
	make build-all

# Version
version: ## Show version information
	@echo "$(BLUE)KubeOpsAI Version Information$(NC)"
	@echo "Docker: $$(docker --version)"
	@echo "kubectl: $$(kubectl version --client --short 2>/dev/null || echo 'Not installed')"
	@echo "Helm: $$(helm version --short 2>/dev/null || echo 'Not installed')"
	@echo "Terraform: $$(terraform version -json 2>/dev/null | jq -r '.terraform_version' || echo 'Not installed')"
	@echo "Python: $$(python --version 2>/dev/null || echo 'Not installed')"
	@echo "k3d: $$(k3d version 2>/dev/null || echo 'Not installed')"

# Made with Bob
