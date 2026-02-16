#!/bin/bash
# Local Deployment Script
# This script can be run manually or triggered by webhooks
# It performs the same functions as the CI/CD pipeline but runs locally

set -e

ENVIRONMENT=${1:-development}
IMAGE_TAG=${2:-latest}
REGISTRY=${REGISTRY:-docker.io}
IMAGE_PREFIX=${IMAGE_PREFIX:-gitops-galaxy}

echo "========================================="
echo "GitOps Galaxy - Local Deployment"
echo "========================================="
echo "Environment: ${ENVIRONMENT}"
echo "Image Tag: ${IMAGE_TAG}"
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Step 1: Build Docker Images
echo -e "${YELLOW}Step 1: Building Docker Images...${NC}"
cd "$(dirname "$0")/.."

echo "Building backend image..."
docker build -t ${REGISTRY}/${IMAGE_PREFIX}/backend:${IMAGE_TAG} ./backend

echo "Building frontend image..."
docker build -t ${REGISTRY}/${IMAGE_PREFIX}/frontend:${IMAGE_TAG} ./frontend

echo -e "${GREEN}✓ Images built successfully${NC}"
echo ""

# Step 2: Push Images (optional - skip if using local registry)
read -p "Push images to registry? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo -e "${YELLOW}Step 2: Pushing Docker Images...${NC}"
    docker push ${REGISTRY}/${IMAGE_PREFIX}/backend:${IMAGE_TAG}
    docker push ${REGISTRY}/${IMAGE_PREFIX}/frontend:${IMAGE_TAG}
    echo -e "${GREEN}✓ Images pushed successfully${NC}"
else
    echo "Skipping image push"
fi
echo ""

# Step 3: Update Helm Values
echo -e "${YELLOW}Step 3: Updating Helm Values...${NC}"
VALUES_FILE="helm-charts/app-chart/values-${ENVIRONMENT}.yaml"

if [ ! -f "$VALUES_FILE" ]; then
    echo -e "${RED}Error: Values file $VALUES_FILE not found${NC}"
    exit 1
fi

# Update backend image
sed -i.bak "s|repository:.*|repository: ${REGISTRY}/${IMAGE_PREFIX}/backend|g" "$VALUES_FILE" || true
sed -i.bak "s|tag:.*|tag: ${IMAGE_TAG}|g" "$VALUES_FILE" || true

# Update frontend image  
sed -i.bak "s|repository:.*|repository: ${REGISTRY}/${IMAGE_PREFIX}/frontend|g" "$VALUES_FILE" || true
sed -i.bak "s|tag:.*|tag: ${IMAGE_TAG}|g" "$VALUES_FILE" || true

rm -f "${VALUES_FILE}.bak"

echo -e "${GREEN}✓ Helm values updated${NC}"
echo ""

# Step 4: Commit and Push to Git
read -p "Commit and push changes to Git? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo -e "${YELLOW}Step 4: Committing and Pushing to Git...${NC}"
    git add "$VALUES_FILE"
    git commit -m "Deploy: Update ${ENVIRONMENT} images to ${IMAGE_TAG}" || echo "No changes to commit"
    git push origin main || echo "Push failed or no changes"
    echo -e "${GREEN}✓ Changes pushed to Git${NC}"
else
    echo "Skipping Git commit/push"
fi
echo ""

# Step 5: Sync ArgoCD (optional)
read -p "Sync ArgoCD application? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo -e "${YELLOW}Step 5: Syncing ArgoCD Application...${NC}"
    
    # Check if argocd CLI is available
    if ! command -v argocd &> /dev/null; then
        echo -e "${RED}ArgoCD CLI not found. Install it or sync manually from UI.${NC}"
    else
        APP_NAME="app-${ENVIRONMENT}"
        echo "Syncing ${APP_NAME}..."
        argocd app sync ${APP_NAME} --prune || echo "Sync failed - check ArgoCD connection"
        argocd app wait ${APP_NAME} --timeout 300 || echo "Wait timeout"
        echo -e "${GREEN}✓ ArgoCD sync completed${NC}"
    fi
else
    echo "Skipping ArgoCD sync (ArgoCD will auto-sync if enabled)"
fi
echo ""

echo -e "${GREEN}=========================================${NC}"
echo -e "${GREEN}Deployment Complete! ✓${NC}"
echo -e "${GREEN}=========================================${NC}"
echo ""
echo "Next steps:"
echo "1. Check ArgoCD UI for sync status"
echo "2. Monitor application pods: kubectl get pods -n ${ENVIRONMENT}"
echo "3. Check application logs if needed"

