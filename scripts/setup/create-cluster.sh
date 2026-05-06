#!/bin/bash

# KubeOpsAI - k3d Cluster Creation Script
# This script creates a local Kubernetes cluster using k3d with all necessary configurations

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
CLUSTER_NAME="${CLUSTER_NAME:-kubeopsai}"
K3S_VERSION="${K3S_VERSION:-v1.28.5-k3s1}"
WORKERS="${WORKERS:-2}"
REGISTRY_PORT="${REGISTRY_PORT:-5000}"

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  KubeOpsAI Cluster Setup${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

# Check if k3d is installed
if ! command -v k3d &> /dev/null; then
    echo -e "${RED}Error: k3d is not installed${NC}"
    echo "Please install k3d: https://k3d.io/v5.6.0/#installation"
    exit 1
fi

# Check if kubectl is installed
if ! command -v kubectl &> /dev/null; then
    echo -e "${RED}Error: kubectl is not installed${NC}"
    echo "Please install kubectl: https://kubernetes.io/docs/tasks/tools/"
    exit 1
fi

# Check if cluster already exists
if k3d cluster list | grep -q "$CLUSTER_NAME"; then
    echo -e "${YELLOW}Cluster '$CLUSTER_NAME' already exists${NC}"
    read -p "Do you want to delete and recreate it? (y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo -e "${YELLOW}Deleting existing cluster...${NC}"
        k3d cluster delete "$CLUSTER_NAME"
    else
        echo -e "${GREEN}Using existing cluster${NC}"
        exit 0
    fi
fi

echo -e "${BLUE}Creating k3d cluster: $CLUSTER_NAME${NC}"
echo "  - K3s version: $K3S_VERSION"
echo "  - Worker nodes: $WORKERS"
echo "  - Registry port: $REGISTRY_PORT"
echo ""

# Create k3d cluster with custom configuration
k3d cluster create "$CLUSTER_NAME" \
    --image "rancher/k3s:$K3S_VERSION" \
    --agents "$WORKERS" \
    --port "8000:80@loadbalancer" \
    --port "8443:443@loadbalancer" \
    --port "9090:9090@loadbalancer" \
    --port "3000:3000@loadbalancer" \
    --port "16686:16686@loadbalancer" \
    --port "8080:8080@loadbalancer" \
    --api-port 6550 \
    --k3s-arg "--disable=traefik@server:0" \
    --registry-create "$CLUSTER_NAME-registry:0.0.0.0:$REGISTRY_PORT" \
    --volume "$(pwd)/observability:/observability@all" \
    --wait

echo -e "${GREEN}✓ Cluster created successfully${NC}"
echo ""

# Wait for cluster to be ready
echo -e "${BLUE}Waiting for cluster to be ready...${NC}"
kubectl wait --for=condition=Ready nodes --all --timeout=300s

echo -e "${GREEN}✓ Cluster is ready${NC}"
echo ""

# Create namespaces
echo -e "${BLUE}Creating namespaces...${NC}"
kubectl create namespace kubeopsai --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace monitoring --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -

echo -e "${GREEN}✓ Namespaces created${NC}"
echo ""

# Label namespaces
kubectl label namespace kubeopsai environment=dev --overwrite
kubectl label namespace monitoring environment=dev --overwrite
kubectl label namespace argocd environment=dev --overwrite

# Display cluster info
echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  Cluster Information${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""
kubectl cluster-info
echo ""

# Display nodes
echo -e "${BLUE}Nodes:${NC}"
kubectl get nodes -o wide
echo ""

# Display namespaces
echo -e "${BLUE}Namespaces:${NC}"
kubectl get namespaces
echo ""

# Save kubeconfig
KUBECONFIG_PATH="$HOME/.kube/config"
echo -e "${BLUE}Kubeconfig saved to: ${GREEN}$KUBECONFIG_PATH${NC}"
echo ""

# Display registry info
echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  Container Registry${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""
echo -e "Registry URL: ${GREEN}localhost:$REGISTRY_PORT${NC}"
echo -e "Registry Name: ${GREEN}k3d-$CLUSTER_NAME-registry${NC}"
echo ""
echo "To push images to the registry:"
echo -e "  ${YELLOW}docker tag myimage:latest localhost:$REGISTRY_PORT/myimage:latest${NC}"
echo -e "  ${YELLOW}docker push localhost:$REGISTRY_PORT/myimage:latest${NC}"
echo ""

# Display port mappings
echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  Port Mappings${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""
echo "  8000  → HTTP (LoadBalancer)"
echo "  8443  → HTTPS (LoadBalancer)"
echo "  9090  → Prometheus"
echo "  3000  → Grafana"
echo "  16686 → Jaeger"
echo "  8080  → ArgoCD"
echo "  $REGISTRY_PORT  → Container Registry"
echo ""

# Display next steps
echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  Next Steps${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""
echo "1. Deploy observability stack:"
echo -e "   ${YELLOW}make deploy-observability${NC}"
echo ""
echo "2. Deploy KubeOpsAI platform:"
echo -e "   ${YELLOW}make deploy-platform${NC}"
echo ""
echo "3. Deploy ArgoCD:"
echo -e "   ${YELLOW}make deploy-argocd${NC}"
echo ""
echo "4. Access services:"
echo -e "   ${YELLOW}make port-forward${NC}"
echo ""

# Create cluster info file
cat > cluster-info.txt <<EOF
KubeOpsAI Cluster Information
==============================

Cluster Name: $CLUSTER_NAME
K3s Version: $K3S_VERSION
Worker Nodes: $WORKERS
Created: $(date)

Kubeconfig: $KUBECONFIG_PATH

Registry:
  URL: localhost:$REGISTRY_PORT
  Name: k3d-$CLUSTER_NAME-registry

Port Mappings:
  8000  → HTTP (LoadBalancer)
  8443  → HTTPS (LoadBalancer)
  9090  → Prometheus
  3000  → Grafana
  16686 → Jaeger
  8080  → ArgoCD
  $REGISTRY_PORT  → Container Registry

Namespaces:
  - kubeopsai (application)
  - monitoring (observability)
  - argocd (gitops)

Access Commands:
  kubectl get pods -n kubeopsai
  kubectl get pods -n monitoring
  kubectl get pods -n argocd
  
Delete Cluster:
  k3d cluster delete $CLUSTER_NAME
EOF

echo -e "${GREEN}✓ Cluster info saved to cluster-info.txt${NC}"
echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  Cluster Setup Complete! 🚀${NC}"
echo -e "${GREEN}========================================${NC}"

# Made with Bob
