# Database Deployment Script for Windows PowerShell
# This script automates the deployment of PostgreSQL using Helm

$ErrorActionPreference = "Stop"

$NAMESPACE = "database"
$RELEASE_NAME = "postgresql"
$CHART_REPO = "bitnami"
$CHART_NAME = "postgresql"
$VALUES_FILE = "values-postgresql.yaml"

Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "PostgreSQL Database Deployment" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""

# Check if Helm is installed
try {
    $helmVersion = helm version --short 2>&1
    if ($LASTEXITCODE -ne 0) {
        throw "Helm not found"
    }
} catch {
    Write-Host "❌ Helm is not installed. Please install Helm 3.x first." -ForegroundColor Red
    exit 1
}

# Check if kubectl is installed
try {
    $kubectlVersion = kubectl version --client --short 2>&1
    if ($LASTEXITCODE -ne 0) {
        throw "kubectl not found"
    }
} catch {
    Write-Host "❌ kubectl is not installed. Please install kubectl first." -ForegroundColor Red
    exit 1
}

# Check if kubectl can connect to cluster
try {
    kubectl cluster-info | Out-Null
    if ($LASTEXITCODE -ne 0) {
        throw "Cannot connect to cluster"
    }
} catch {
    Write-Host "❌ Cannot connect to Kubernetes cluster. Please check your kubeconfig." -ForegroundColor Red
    exit 1
}

Write-Host "✓ Prerequisites check passed" -ForegroundColor Green
Write-Host ""

# Add Bitnami Helm repository
Write-Host "Adding Bitnami Helm repository..." -ForegroundColor Yellow
try {
    helm repo add ${CHART_REPO} https://charts.bitnami.com/bitnami 2>&1 | Out-Null
} catch {
    Write-Host "Repository may already exist, continuing..." -ForegroundColor Yellow
}
helm repo update | Out-Null

Write-Host "✓ Helm repository configured" -ForegroundColor Green
Write-Host ""

# Create namespace if it doesn't exist
Write-Host "Creating namespace '${NAMESPACE}'..." -ForegroundColor Yellow
kubectl create namespace ${NAMESPACE} --dry-run=client -o yaml | kubectl apply -f - | Out-Null

Write-Host "✓ Namespace created/verified" -ForegroundColor Green
Write-Host ""

# Deploy PostgreSQL
Write-Host "Deploying PostgreSQL..." -ForegroundColor Yellow
$existingRelease = helm list -n ${NAMESPACE} -q | Select-String -Pattern "^${RELEASE_NAME}$"
if ($existingRelease) {
    Write-Host "⚠️  PostgreSQL is already installed. Upgrading..." -ForegroundColor Yellow
    helm upgrade ${RELEASE_NAME} ${CHART_REPO}/${CHART_NAME} `
        -f ${VALUES_FILE} `
        -n ${NAMESPACE}
} else {
    Write-Host "Installing PostgreSQL..." -ForegroundColor Yellow
    helm install ${RELEASE_NAME} ${CHART_REPO}/${CHART_NAME} `
        -f ${VALUES_FILE} `
        -n ${NAMESPACE}
}

Write-Host "✓ PostgreSQL deployment initiated" -ForegroundColor Green
Write-Host ""

# Wait for PostgreSQL to be ready
Write-Host "Waiting for PostgreSQL pod to be ready..." -ForegroundColor Yellow
try {
    kubectl wait --for=condition=ready pod `
        -l app.kubernetes.io/name=postgresql `
        -n ${NAMESPACE} `
        --timeout=300s | Out-Null
} catch {
    Write-Host "❌ PostgreSQL pod did not become ready in time" -ForegroundColor Red
    Write-Host "Checking pod status..." -ForegroundColor Yellow
    kubectl get pods -n ${NAMESPACE}
    exit 1
}

Write-Host "✓ PostgreSQL is ready!" -ForegroundColor Green
Write-Host ""

# Display deployment information
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "Deployment Information" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Namespace: ${NAMESPACE}"
Write-Host "Release: ${RELEASE_NAME}"
Write-Host ""
Write-Host "Pods:" -ForegroundColor Yellow
kubectl get pods -n ${NAMESPACE}
Write-Host ""
Write-Host "Services:" -ForegroundColor Yellow
kubectl get svc -n ${NAMESPACE}
Write-Host ""
Write-Host "Persistent Volume Claims:" -ForegroundColor Yellow
kubectl get pvc -n ${NAMESPACE}
Write-Host ""

# Get database credentials
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "Database Credentials" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""

$userSecret = kubectl get secret ${RELEASE_NAME} -n ${NAMESPACE} -o jsonpath='{.data.user}' | ForEach-Object { [System.Text.Encoding]::UTF8.GetString([System.Convert]::FromBase64String($_)) }
$passwordSecret = kubectl get secret ${RELEASE_NAME} -n ${NAMESPACE} -o jsonpath='{.data.password}' | ForEach-Object { [System.Text.Encoding]::UTF8.GetString([System.Convert]::FromBase64String($_)) }
$databaseSecret = kubectl get secret ${RELEASE_NAME} -n ${NAMESPACE} -o jsonpath='{.data.database}' | ForEach-Object { [System.Text.Encoding]::UTF8.GetString([System.Convert]::FromBase64String($_)) }

Write-Host "Username: $userSecret"
Write-Host "Password: $passwordSecret"
Write-Host "Database: $databaseSecret"
Write-Host ""

# Ask if user wants to run test job
$response = Read-Host "Do you want to run the database connection test job? (y/n)"
if ($response -eq "y" -or $response -eq "Y") {
    Write-Host "Running database connection test..." -ForegroundColor Yellow
    kubectl apply -f job-test-connection.yaml -n ${NAMESPACE} | Out-Null
    Write-Host ""
    Write-Host "Waiting for job to complete..." -ForegroundColor Yellow
    try {
        kubectl wait --for=condition=complete job/postgresql-test-connection -n ${NAMESPACE} --timeout=120s | Out-Null
    } catch {
        Write-Host "⚠️  Job did not complete in time. Check logs:" -ForegroundColor Yellow
        Write-Host "kubectl logs job/postgresql-test-connection -n ${NAMESPACE}" -ForegroundColor Yellow
        exit 1
    }
    Write-Host ""
    Write-Host "✓ Test job completed successfully!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Test job logs:" -ForegroundColor Yellow
    kubectl logs job/postgresql-test-connection -n ${NAMESPACE}
    Write-Host ""
    Write-Host "To clean up the test job:" -ForegroundColor Yellow
    Write-Host "kubectl delete job postgresql-test-connection -n ${NAMESPACE}" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "Deployment Complete! ✓" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "1. Verify data persistence (see README.md)"
Write-Host "2. Integrate database with your application"
Write-Host "3. Set up backups for production"
Write-Host ""

