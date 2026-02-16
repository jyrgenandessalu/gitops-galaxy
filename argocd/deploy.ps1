# ArgoCD Deployment Script for Windows PowerShell
# This script automates the deployment of ArgoCD using Helm

$ErrorActionPreference = "Stop"

$NAMESPACE = "argocd"
$RELEASE_NAME = "argocd"
$CHART_REPO = "argo"
$CHART_NAME = "argo-cd"
$VALUES_FILE = "values-argocd.yaml"

Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "ArgoCD Deployment" -ForegroundColor Cyan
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

# Add ArgoCD Helm repository
Write-Host "Adding ArgoCD Helm repository..." -ForegroundColor Yellow
try {
    helm repo add ${CHART_REPO} https://argoproj.github.io/argo-helm 2>&1 | Out-Null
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

# Deploy ArgoCD
Write-Host "Deploying ArgoCD..." -ForegroundColor Yellow
$existingRelease = helm list -n ${NAMESPACE} -q | Select-String -Pattern "^${RELEASE_NAME}$"
if ($existingRelease) {
    Write-Host "⚠️  ArgoCD is already installed. Upgrading..." -ForegroundColor Yellow
    helm upgrade ${RELEASE_NAME} ${CHART_REPO}/${CHART_NAME} `
        -f ${VALUES_FILE} `
        -n ${NAMESPACE}
} else {
    Write-Host "Installing ArgoCD..." -ForegroundColor Yellow
    helm install ${RELEASE_NAME} ${CHART_REPO}/${CHART_NAME} `
        -f ${VALUES_FILE} `
        -n ${NAMESPACE}
}

Write-Host "✓ ArgoCD deployment initiated" -ForegroundColor Green
Write-Host ""

# Wait for ArgoCD server to be ready
Write-Host "Waiting for ArgoCD server to be ready..." -ForegroundColor Yellow
try {
    kubectl wait --for=condition=ready pod `
        -l app.kubernetes.io/name=argocd-server `
        -n ${NAMESPACE} `
        --timeout=300s | Out-Null
} catch {
    Write-Host "⚠️  ArgoCD server did not become ready in time" -ForegroundColor Yellow
    Write-Host "Checking pod status..." -ForegroundColor Yellow
    kubectl get pods -n ${NAMESPACE}
    exit 1
}

Write-Host "✓ ArgoCD server is ready!" -ForegroundColor Green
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

# Get admin password
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "ArgoCD Admin Credentials" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Username: admin"
Write-Host "Password:"
$passwordSecret = kubectl -n ${NAMESPACE} get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' 2>&1
if ($LASTEXITCODE -eq 0) {
    $password = [System.Text.Encoding]::UTF8.GetString([System.Convert]::FromBase64String($passwordSecret))
    Write-Host $password
} else {
    Write-Host "⚠️  Could not retrieve password. Secret may not be ready yet." -ForegroundColor Yellow
}
Write-Host ""

# Apply RBAC configuration
Write-Host "Applying RBAC configuration..." -ForegroundColor Yellow
if (Test-Path "rbac\argocd-rbac.yaml") {
    kubectl apply -f rbac\argocd-rbac.yaml | Out-Null
    Write-Host "✓ RBAC configuration applied" -ForegroundColor Green
} else {
    Write-Host "⚠️  RBAC configuration file not found, skipping..." -ForegroundColor Yellow
}
Write-Host ""

Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "Access ArgoCD UI" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Port forward to ArgoCD server:" -ForegroundColor Yellow
Write-Host "  kubectl port-forward svc/argocd-server -n ${NAMESPACE} 8080:443"
Write-Host ""
Write-Host "Then access at: https://localhost:8080"
Write-Host "  Username: admin"
Write-Host "  Password: (shown above)"
Write-Host ""
Write-Host "Or use HTTP (insecure mode enabled):" -ForegroundColor Yellow
Write-Host "  kubectl port-forward svc/argocd-server -n ${NAMESPACE} 8080:80"
Write-Host "  Access at: http://localhost:8080"
Write-Host ""

Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "Deployment Complete! ✓" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "1. Access ArgoCD UI and login"
Write-Host "2. Configure Git repository connection"
Write-Host "3. Create ArgoCD Applications"
Write-Host "4. Set up ArgoCD Image Updater"
Write-Host ""

