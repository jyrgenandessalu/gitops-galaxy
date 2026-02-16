#!/bin/bash
# Script to rollback ArgoCD application to previous version
# Used by CI/CD pipeline on deployment failure

set -e

ENVIRONMENT=${1:-development}
ARGOCD_SERVER=${ARGOCD_SERVER:-"localhost:8080"}
ARGOCD_USERNAME=${ARGOCD_USERNAME:-"admin"}
ARGOCD_PASSWORD=${ARGOCD_PASSWORD:-""}
APP_NAME="app-${ENVIRONMENT}"

if [ -z "$ARGOCD_PASSWORD" ]; then
    echo "Error: ARGOCD_PASSWORD not set"
    exit 1
fi

echo "Rolling back ArgoCD application: ${APP_NAME}"

# Login to ArgoCD
argocd login "${ARGOCD_SERVER}" \
    --username "${ARGOCD_USERNAME}" \
    --password "${ARGOCD_PASSWORD}" \
    --insecure

# Get application history
echo "Application history:"
argocd app history "${APP_NAME}"

# Rollback to previous revision
echo "Rolling back to previous revision..."
argocd app rollback "${APP_NAME}"

# Wait for rollback to complete
echo "Waiting for rollback to complete..."
argocd app wait "${APP_NAME}" --timeout 300

# Get application status
echo "Application status after rollback:"
argocd app get "${APP_NAME}"

echo "Rollback completed!"

