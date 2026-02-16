# PowerShell Script to Deploy Multi-Environment Setup
# This script creates namespaces, resource quotas, and limit ranges for all environments

param(
    [switch]$SkipNamespaces = $false,
    [switch]$SkipQuotas = $false,
    [switch]$SkipLimitRanges = $false
)

$ErrorActionPreference = "Stop"

Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "Multi-Environment Setup Deployment" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""

# Get script directory
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$namespaceDir = $scriptDir

# Step 1: Create Namespaces
if (-not $SkipNamespaces) {
    Write-Host "Step 1: Creating Namespaces..." -ForegroundColor Yellow
    kubectl apply -f "$namespaceDir\namespaces.yaml"
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to create namespaces"
    }
    Write-Host "✓ Namespaces created" -ForegroundColor Green
    Write-Host ""
    
    # Wait for namespaces to be ready
    Write-Host "Waiting for namespaces to be ready..." -ForegroundColor Gray
    Start-Sleep -Seconds 2
} else {
    Write-Host "Skipping namespace creation" -ForegroundColor Gray
    Write-Host ""
}

# Step 2: Create Resource Quotas
if (-not $SkipQuotas) {
    Write-Host "Step 2: Creating Resource Quotas..." -ForegroundColor Yellow
    kubectl apply -f "$namespaceDir\resource-quotas.yaml"
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to create resource quotas"
    }
    Write-Host "✓ Resource quotas created" -ForegroundColor Green
    Write-Host ""
} else {
    Write-Host "Skipping resource quota creation" -ForegroundColor Gray
    Write-Host ""
}

# Step 3: Create Limit Ranges
if (-not $SkipLimitRanges) {
    Write-Host "Step 3: Creating Limit Ranges..." -ForegroundColor Yellow
    kubectl apply -f "$namespaceDir\limit-ranges.yaml"
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to create limit ranges"
    }
    Write-Host "✓ Limit ranges created" -ForegroundColor Green
    Write-Host ""
} else {
    Write-Host "Skipping limit range creation" -ForegroundColor Gray
    Write-Host ""
}

# Step 4: Verify Deployment
Write-Host "Step 4: Verifying Deployment..." -ForegroundColor Yellow

Write-Host "Namespaces:" -ForegroundColor Gray
kubectl get namespaces | Select-String -Pattern "development|staging|production"
Write-Host ""

Write-Host "Resource Quotas:" -ForegroundColor Gray
kubectl get resourcequota --all-namespaces | Select-String -Pattern "development|staging|production"
Write-Host ""

Write-Host "Limit Ranges:" -ForegroundColor Gray
kubectl get limitrange --all-namespaces | Select-String -Pattern "development|staging|production"
Write-Host ""

Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "Multi-Environment Setup Complete! ✓" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "1. Apply ArgoCD Applications for staging and production:"
Write-Host "   kubectl apply -f argocd\applications\app-staging.yaml"
Write-Host "   kubectl apply -f argocd\applications\app-production.yaml"
Write-Host ""
Write-Host "2. Check ArgoCD UI to see all environments"
Write-Host "3. Monitor deployments across environments"
Write-Host ""

