#!/bin/bash
# Database Deployment Script
# This script automates the deployment of PostgreSQL using Helm

set -e

NAMESPACE="database"
RELEASE_NAME="postgresql"
CHART_REPO="bitnami"
CHART_NAME="postgresql"
VALUES_FILE="values-postgresql.yaml"

echo "========================================="
echo "PostgreSQL Database Deployment"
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

# Add Bitnami Helm repository
echo "Adding Bitnami Helm repository..."
helm repo add ${CHART_REPO} https://charts.bitnami.com/bitnami 2>/dev/null || echo "Repository already exists"
helm repo update

echo "✓ Helm repository configured"
echo ""

# Create namespace if it doesn't exist
echo "Creating namespace '${NAMESPACE}'..."
kubectl create namespace ${NAMESPACE} --dry-run=client -o yaml | kubectl apply -f -

echo "✓ Namespace created/verified"
echo ""

# Deploy PostgreSQL
echo "Deploying PostgreSQL..."
if helm list -n ${NAMESPACE} | grep -q ${RELEASE_NAME}; then
    echo "⚠️  PostgreSQL is already installed. Upgrading..."
    helm upgrade ${RELEASE_NAME} ${CHART_REPO}/${CHART_NAME} \
        -f ${VALUES_FILE} \
        -n ${NAMESPACE}
else
    echo "Installing PostgreSQL..."
    helm install ${RELEASE_NAME} ${CHART_REPO}/${CHART_NAME} \
        -f ${VALUES_FILE} \
        -n ${NAMESPACE}
fi

echo "✓ PostgreSQL deployment initiated"
echo ""

# Wait for PostgreSQL to be ready
echo "Waiting for PostgreSQL pod to be ready..."
kubectl wait --for=condition=ready pod \
    -l app.kubernetes.io/name=postgresql \
    -n ${NAMESPACE} \
    --timeout=300s || {
    echo "❌ PostgreSQL pod did not become ready in time"
    echo "Checking pod status..."
    kubectl get pods -n ${NAMESPACE}
    exit 1
}

echo "✓ PostgreSQL is ready!"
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
echo "Persistent Volume Claims:"
kubectl get pvc -n ${NAMESPACE}
echo ""

# Get database credentials
echo "========================================="
echo "Database Credentials"
echo "========================================="
echo ""
echo "Username: $(kubectl get secret ${RELEASE_NAME} -n ${NAMESPACE} -o jsonpath='{.data.user}' | base64 -d)"
echo "Password: $(kubectl get secret ${RELEASE_NAME} -n ${NAMESPACE} -o jsonpath='{.data.password}' | base64 -d)"
echo "Database: $(kubectl get secret ${RELEASE_NAME} -n ${NAMESPACE} -o jsonpath='{.data.database}' | base64 -d)"
echo ""

# Ask if user wants to run test job
read -p "Do you want to run the database connection test job? (y/n) " -n 1 -r
echo ""
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "Running database connection test..."
    kubectl apply -f job-test-connection.yaml -n ${NAMESPACE}
    echo ""
    echo "Waiting for job to complete..."
    kubectl wait --for=condition=complete job/postgresql-test-connection -n ${NAMESPACE} --timeout=120s || {
        echo "⚠️  Job did not complete in time. Check logs:"
        echo "kubectl logs job/postgresql-test-connection -n ${NAMESPACE}"
        exit 1
    }
    echo ""
    echo "✓ Test job completed successfully!"
    echo ""
    echo "Test job logs:"
    kubectl logs job/postgresql-test-connection -n ${NAMESPACE}
    echo ""
    echo "To clean up the test job:"
    echo "kubectl delete job postgresql-test-connection -n ${NAMESPACE}"
fi

echo ""
echo "========================================="
echo "Deployment Complete! ✓"
echo "========================================="
echo ""
echo "Next steps:"
echo "1. Verify data persistence (see README.md)"
echo "2. Integrate database with your application"
echo "3. Set up backups for production"
echo ""

