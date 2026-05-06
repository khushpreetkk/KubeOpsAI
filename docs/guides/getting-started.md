# Getting Started with KubeOpsAI

This guide will help you set up and run KubeOpsAI on your local machine.

## 📋 Prerequisites

Before you begin, ensure you have the following tools installed:

### Required Tools

| Tool | Version | Purpose | Installation |
|------|---------|---------|--------------|
| **Docker** | 20.10+ | Container runtime | [Install Docker](https://docs.docker.com/get-docker/) |
| **kubectl** | 1.25+ | Kubernetes CLI | [Install kubectl](https://kubernetes.io/docs/tasks/tools/) |
| **k3d** | 5.0+ | Local Kubernetes | [Install k3d](https://k3d.io/v5.6.0/#installation) |
| **Helm** | 3.10+ | Package manager | [Install Helm](https://helm.sh/docs/intro/install/) |
| **Python** | 3.11+ | Backend runtime | [Install Python](https://www.python.org/downloads/) |
| **Terraform** | 1.5+ | Infrastructure as Code | [Install Terraform](https://developer.hashicorp.com/terraform/downloads) |
| **Git** | 2.x+ | Version control | [Install Git](https://git-scm.com/downloads) |

### Optional Tools

| Tool | Purpose |
|------|---------|
| **ArgoCD CLI** | GitOps management |
| **k9s** | Kubernetes TUI |
| **kubectx/kubens** | Context switching |
| **GitHub CLI (gh)** | GitHub operations |

### Quick Installation (Linux/macOS)

```bash
# Run the automated installation script
./scripts/setup/install-tools.sh
```

## 🚀 Quick Start (5 Minutes)

### 1. Clone the Repository

```bash
git clone https://github.com/yourusername/kubeopsai.git
cd kubeopsai
```

### 2. Automated Setup

```bash
# Complete setup with one command
make setup
```

This will:
- Create a k3d Kubernetes cluster
- Deploy the observability stack (Prometheus, Grafana, Loki, Jaeger)
- Deploy KubeOpsAI platform services
- Set up ArgoCD for GitOps

### 3. Access the Platform

```bash
# Set up port forwarding
make port-forward
```

Access the services:
- **API Gateway**: http://localhost:8000
- **API Documentation**: http://localhost:8000/docs
- **Grafana**: http://localhost:3000 (admin/prom-operator)
- **Prometheus**: http://localhost:9090
- **Jaeger**: http://localhost:16686
- **ArgoCD**: https://localhost:8080

## 📖 Detailed Setup

### Step 1: Create Kubernetes Cluster

```bash
# Create k3d cluster with custom configuration
./scripts/setup/create-cluster.sh

# Verify cluster is running
kubectl cluster-info
kubectl get nodes
```

**Cluster Configuration:**
- 1 control plane node
- 2 worker nodes
- Local container registry on port 5000
- Pre-configured port mappings for services

### Step 2: Deploy Observability Stack

```bash
# Add Helm repositories
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo add grafana https://grafana.github.io/helm-charts
helm repo add jaegertracing https://jaegertracing.github.io/helm-charts
helm repo update

# Deploy monitoring stack
make deploy-observability

# Verify deployment
kubectl get pods -n monitoring
```

**Observability Components:**
- **Prometheus**: Metrics collection and storage
- **Grafana**: Visualization and dashboards
- **Loki**: Log aggregation
- **Promtail**: Log collection
- **Jaeger**: Distributed tracing
- **Alertmanager**: Alert management

### Step 3: Deploy KubeOpsAI Platform

```bash
# Build Docker images
make build-all

# Deploy platform services
make deploy-platform

# Check deployment status
kubectl get pods -n kubeopsai
helm status kubeopsai -n kubeopsai
```

**Platform Services:**
- **API Gateway**: Main entry point
- **Incident Detector**: Real-time incident detection
- **AI Analyzer**: LLM-powered root cause analysis
- **Remediation Executor**: Automated remediation
- **Metrics Collector**: Custom metrics aggregation
- **Log Processor**: Log processing pipeline
- **Event Handler**: Kubernetes event processing

### Step 4: Set Up GitOps with ArgoCD

```bash
# Deploy ArgoCD
make deploy-argocd

# Get admin password
kubectl -n argocd get secret argocd-initial-admin-secret \
  -o jsonpath="{.data.password}" | base64 -d

# Access ArgoCD UI
kubectl port-forward svc/argocd-server -n argocd 8080:443

# Apply ArgoCD applications
kubectl apply -f gitops/apps/
kubectl apply -f gitops/infrastructure/
```

## 🔧 Configuration

### Environment Variables

Create a `.env` file in the project root:

```bash
# Database
DATABASE_URL=postgresql://kubeopsai:password@postgres:5432/kubeopsai

# Redis
REDIS_URL=redis://redis:6379

# Message Broker
RABBITMQ_URL=amqp://kubeopsai:password@rabbitmq:5672

# AI/LLM
OLLAMA_URL=http://ollama:11434
OPENAI_API_KEY=your-api-key-here  # Optional

# Logging
LOG_LEVEL=INFO

# Kubernetes
KUBECONFIG=/path/to/kubeconfig
```

### Helm Values

Customize deployment by editing Helm values:

```bash
# Edit development values
vim infrastructure/helm/kubeopsai/values-dev.yaml

# Deploy with custom values
helm upgrade --install kubeopsai ./infrastructure/helm/kubeopsai \
  --namespace kubeopsai \
  --values infrastructure/helm/kubeopsai/values-dev.yaml
```

## 🧪 Verify Installation

### Check All Services

```bash
# Check cluster status
make status

# View logs
make logs

# Run health checks
kubectl get pods -A
kubectl get svc -A
```

### Test API Endpoints

```bash
# Health check
curl http://localhost:8000/health

# API documentation
open http://localhost:8000/docs

# Test incident detection
curl -X POST http://localhost:8000/api/v1/incidents \
  -H "Content-Type: application/json" \
  -d '{
    "type": "pod_crash",
    "severity": "high",
    "pod_name": "test-pod",
    "namespace": "default"
  }'
```

### Access Dashboards

```bash
# Grafana (admin/prom-operator)
open http://localhost:3000

# Prometheus
open http://localhost:9090

# Jaeger
open http://localhost:16686

# ArgoCD
open https://localhost:8080
```

## 🎯 Next Steps

### 1. Explore the Platform

- **View Dashboards**: Check pre-built Grafana dashboards
- **Test Incident Detection**: Trigger test incidents
- **Explore AI Analysis**: Analyze sample logs
- **Monitor Metrics**: View Prometheus metrics

### 2. Development

```bash
# Start local development environment
make dev

# Run tests
make test

# Run linters
make lint
```

### 3. Learn More

- [Architecture Overview](../architecture/system-design.md)
- [API Documentation](../api/README.md)
- [Deployment Guide](deployment.md)
- [Troubleshooting](troubleshooting.md)

## 🐛 Troubleshooting

### Cluster Creation Issues

```bash
# Delete and recreate cluster
k3d cluster delete kubeopsai
./scripts/setup/create-cluster.sh
```

### Pod Not Starting

```bash
# Check pod status
kubectl describe pod <pod-name> -n kubeopsai

# View logs
kubectl logs <pod-name> -n kubeopsai

# Check events
kubectl get events -n kubeopsai --sort-by='.lastTimestamp'
```

### Port Forwarding Issues

```bash
# Kill existing port forwards
pkill -f "kubectl port-forward"

# Restart port forwarding
make port-forward
```

### Helm Deployment Issues

```bash
# Check Helm release status
helm list -n kubeopsai

# View Helm release history
helm history kubeopsai -n kubeopsai

# Rollback if needed
helm rollback kubeopsai -n kubeopsai
```

## 🧹 Cleanup

### Remove Platform

```bash
# Delete platform deployment
helm uninstall kubeopsai -n kubeopsai

# Delete observability stack
helm uninstall prometheus -n monitoring
helm uninstall loki -n monitoring
helm uninstall jaeger -n monitoring
```

### Delete Cluster

```bash
# Delete k3d cluster
k3d cluster delete kubeopsai

# Or use make command
make destroy
```

### Clean Docker Images

```bash
# Remove KubeOpsAI images
make clean-docker

# Remove all unused Docker resources
docker system prune -a
```

## 📚 Additional Resources

- [Official Documentation](https://docs.kubeopsai.io)
- [GitHub Repository](https://github.com/yourusername/kubeopsai)
- [GitHub Discussions](https://github.com/yourusername/kubeopsai/discussions)
- [Issue Tracker](https://github.com/yourusername/kubeopsai/issues)

## 💬 Getting Help

- **GitHub Issues**: Report bugs or request features
- **GitHub Discussions**: Ask questions and share ideas
- **Contributing**: See [CONTRIBUTING.md](../../CONTRIBUTING.md)

---

**Ready to dive deeper?** Check out the [Architecture Guide](../architecture/system-design.md) to understand how KubeOpsAI works under the hood.