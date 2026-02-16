#!/bin/bash
# Script to sync ArgoCD applications
# Used by CI/CD pipeline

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

echo "Syncing ArgoCD application: ${APP_NAME}"

# Login to ArgoCD
argocd login "${ARGOCD_SERVER}" \
    --username "${ARGOCD_USERNAME}" \
    --password "${ARGOCD_PASSWORD}" \
    --insecure

# Sync the application
echo "Triggering sync for ${APP_NAME}..."
argocd app sync "${APP_NAME}" --prune

# Wait for sync to complete
echo "Waiting for sync to complete (timeout: 5 minutes)..."
argocd app wait "${APP_NAME}" --timeout 300

# Get application status
echo "Application status:"
argocd app get "${APP_NAME}"

# Check if sync was successful
SYNC_STATUS=$(argocd app get "${APP_NAME}" -o json | jq -r '.status.sync.status')
HEALTH_STATUS=$(argocd app get "${APP_NAME}" -o json | jq -r '.status.health.status')

if [ "$SYNC_STATUS" != "Synced" ] || [ "$HEALTH_STATUS" != "Healthy" ]; then
    echo "Warning: Application is not fully synced or healthy"
    echo "Sync Status: ${SYNC_STATUS}"
    echo "Health Status: ${HEALTH_STATUS}"
    exit 1
fi

echo "Sync completed successfully!"

