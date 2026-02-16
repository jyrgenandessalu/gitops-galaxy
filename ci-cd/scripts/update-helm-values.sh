#!/bin/bash
# Script to update Helm values files with new image tags
# Used by CI/CD pipeline

set -e

ENVIRONMENT=${1:-development}
BACKEND_IMAGE=${2:-""}
FRONTEND_IMAGE=${3:-""}
VALUES_FILE="helm-charts/app-chart/values-${ENVIRONMENT}.yaml"

if [ ! -f "$VALUES_FILE" ]; then
    echo "Error: Values file $VALUES_FILE not found"
    exit 1
fi

echo "Updating $VALUES_FILE with new image tags..."

# Extract repository and tag from image strings
if [ -n "$BACKEND_IMAGE" ]; then
    BACKEND_REPO=$(echo "$BACKEND_IMAGE" | cut -d: -f1)
    BACKEND_TAG=$(echo "$BACKEND_IMAGE" | cut -d: -f2)
    
    # Update backend image in values file
    if grep -q "backend:" "$VALUES_FILE"; then
        # Update existing backend section
        sed -i "s|repository:.*|repository: ${BACKEND_REPO}|g" "$VALUES_FILE" || true
        sed -i "s|tag:.*|tag: ${BACKEND_TAG}|g" "$VALUES_FILE" || true
    else
        # Add backend section
        cat >> "$VALUES_FILE" << EOF

backend:
  image:
    repository: ${BACKEND_REPO}
    tag: ${BACKEND_TAG}
EOF
    fi
    echo "Updated backend image: ${BACKEND_IMAGE}"
fi

if [ -n "$FRONTEND_IMAGE" ]; then
    FRONTEND_REPO=$(echo "$FRONTEND_IMAGE" | cut -d: -f1)
    FRONTEND_TAG=$(echo "$FRONTEND_IMAGE" | cut -d: -f2)
    
    # Update frontend image in values file
    if grep -q "frontend:" "$VALUES_FILE"; then
        # Update existing frontend section
        sed -i "s|repository:.*|repository: ${FRONTEND_REPO}|g" "$VALUES_FILE" || true
        sed -i "s|tag:.*|tag: ${FRONTEND_TAG}|g" "$VALUES_FILE" || true
    else
        # Add frontend section
        cat >> "$VALUES_FILE" << EOF

frontend:
  image:
    repository: ${FRONTEND_REPO}
    tag: ${FRONTEND_TAG}
EOF
    fi
    echo "Updated frontend image: ${FRONTEND_IMAGE}"
fi

echo "Values file updated successfully!"

