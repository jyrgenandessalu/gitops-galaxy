#!/bin/bash
# Bash Script to Deploy Multi-Environment Setup
# This script creates namespaces, resource quotas, and limit ranges for all environments

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
NAMESPACE_DIR="$SCRIPT_DIR"

echo "========================================="
echo "Multi-Environment Setup Deployment"
echo "========================================="
echo ""

# Step 1: Create Namespaces
echo "Step 1: Creating Namespaces..."
kubectl apply -f "$NAMESPACE_DIR/namespaces.yaml"
echo "✓ Namespaces created"
echo ""

# Wait for namespaces to be ready
echo "Waiting for namespaces to be ready..."
sleep 2

# Step 2: Create Resource Quotas
echo "Step 2: Creating Resource Quotas..."
kubectl apply -f "$NAMESPACE_DIR/resource-quotas.yaml"
echo "✓ Resource quotas created"
echo ""

# Step 3: Create Limit Ranges
echo "Step 3: Creating Limit Ranges..."
kubectl apply -f "$NAMESPACE_DIR/limit-ranges.yaml"
echo "✓ Limit ranges created"
echo ""

# Step 4: Verify Deployment
echo "Step 4: Verifying Deployment..."

echo "Namespaces:"
kubectl get namespaces | grep -E "development|staging|production"
echo ""

echo "Resource Quotas:"
kubectl get resourcequota --all-namespaces | grep -E "development|staging|production"
echo ""

echo "Limit Ranges:"
kubectl get limitrange --all-namespaces | grep -E "development|staging|production"
echo ""

echo "========================================="
echo "Multi-Environment Setup Complete! ✓"
echo "========================================="
echo ""
echo "Next steps:"
echo "1. Apply ArgoCD Applications for staging and production:"
echo "   kubectl apply -f argocd/applications/app-staging.yaml"
echo "   kubectl apply -f argocd/applications/app-production.yaml"
echo ""
echo "2. Check ArgoCD UI to see all environments"
echo "3. Monitor deployments across environments"
echo ""

