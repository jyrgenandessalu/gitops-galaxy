#!/bin/bash
# ArgoCD Deployment Script
# This script automates the deployment of ArgoCD using Helm

set -e

NAMESPACE="argocd"
RELEASE_NAME="argocd"
CHART_REPO="argo"
CHART_NAME="argo-cd"
VALUES_FILE="values-argocd.yaml"

echo "========================================="
echo "ArgoCD Deployment"
echo "========================================="
echo ""

# Check if Helm is installed
if ! command -v helm &> /dev/null; then
    echo "❌ Helm is not installed. Please install Helm 3.x first."
    exit 1
fi

# Check if kubectl is installed
if ! command -v kubectl &> /dev/null; then
    echo "❌ kubectl is not installed. Please install kubectl first."
    exit 1
fi

# Check if kubectl can connect to cluster
if ! kubectl cluster-info &> /dev/null; then
    echo "❌ Cannot connect to Kubernetes cluster. Please check your kubeconfig."
    exit 1
fi

echo "✓ Prerequisites check passed"
echo ""

# Add ArgoCD Helm repository
echo "Adding ArgoCD Helm repository..."
helm repo add ${CHART_REPO} https://argoproj.github.io/argo-helm 2>/dev/null || echo "Repository already exists"
helm repo update

echo "✓ Helm repository configured"
echo ""

# Create namespace if it doesn't exist
echo "Creating namespace '${NAMESPACE}'..."
kubectl create namespace ${NAMESPACE} --dry-run=client -o yaml | kubectl apply -f -

echo "✓ Namespace created/verified"
echo ""

# Deploy ArgoCD
echo "Deploying ArgoCD..."
if helm list -n ${NAMESPACE} | grep -q ${RELEASE_NAME}; then
    echo "⚠️  ArgoCD is already installed. Upgrading..."
    helm upgrade ${RELEASE_NAME} ${CHART_REPO}/${CHART_NAME} \
        -f ${VALUES_FILE} \
        -n ${NAMESPACE}
else
    echo "Installing ArgoCD..."
    helm install ${RELEASE_NAME} ${CHART_REPO}/${CHART_NAME} \
        -f ${VALUES_FILE} \
        -n ${NAMESPACE}
fi

echo "✓ ArgoCD deployment initiated"
echo ""

# Wait for ArgoCD server to be ready
echo "Waiting for ArgoCD server to be ready..."
kubectl wait --for=condition=ready pod \
    -l app.kubernetes.io/name=argocd-server \
    -n ${NAMESPACE} \
    --timeout=300s || {
    echo "⚠️  ArgoCD server did not become ready in time"
    echo "Checking pod status..."
    kubectl get pods -n ${NAMESPACE}
    exit 1
}

echo "✓ ArgoCD server is ready!"
echo ""

# Display deployment information
echo "========================================="
echo "Deployment Information"
echo "========================================="
echo ""
echo "Namespace: ${NAMESPACE}"
echo "Release: ${RELEASE_NAME}"
echo ""
echo "Pods:"
kubectl get pods -n ${NAMESPACE}
echo ""
echo "Services:"
kubectl get svc -n ${NAMESPACE}
echo ""

# Get admin password
echo "========================================="
echo "ArgoCD Admin Credentials"
echo "========================================="
echo ""
echo "Username: admin"
echo "Password:"
kubectl -n ${NAMESPACE} get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d && echo
echo ""

# Apply RBAC configuration
echo "Applying RBAC configuration..."
if [ -f "rbac/argocd-rbac.yaml" ]; then
    kubectl apply -f rbac/argocd-rbac.yaml
    echo "✓ RBAC configuration applied"
else
    echo "⚠️  RBAC configuration file not found, skipping..."
fi
echo ""

echo "========================================="
echo "Access ArgoCD UI"
echo "========================================="
echo ""
echo "Port forward to ArgoCD server:"
echo "  kubectl port-forward svc/argocd-server -n ${NAMESPACE} 8080:443"
echo ""
echo "Then access at: https://localhost:8080"
echo "  Username: admin"
echo "  Password: (shown above)"
echo ""
echo "Or use HTTP (insecure mode enabled):"
echo "  kubectl port-forward svc/argocd-server -n ${NAMESPACE} 8080:80"
echo "  Access at: http://localhost:8080"
echo ""

echo "========================================="
echo "Deployment Complete! ✓"
echo "========================================="
echo ""
echo "Next steps:"
echo "1. Access ArgoCD UI and login"
echo "2. Configure Git repository connection"
echo "3. Create ArgoCD Applications"
echo "4. Set up ArgoCD Image Updater"
echo ""

