# Local Deployment Script for Windows PowerShell
# This script can be run manually or triggered by webhooks
# It performs the same functions as the CI/CD pipeline but runs locally

param(
    [string]$Environment = "development",
    [string]$ImageTag = "latest",
    [string]$Registry = "docker.io",
    [string]$ImagePrefix = "gitops-galaxy"
)

$ErrorActionPreference = "Stop"

Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "GitOps Galaxy - Local Deployment" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Environment: $Environment"
Write-Host "Image Tag: $ImageTag"
Write-Host ""

# Step 1: Build Docker Images
Write-Host "Step 1: Building Docker Images..." -ForegroundColor Yellow
Set-Location $PSScriptRoot\..

Write-Host "Building backend image..." -ForegroundColor Gray
docker build -t "${Registry}/${ImagePrefix}/backend:${ImageTag}" ./backend

Write-Host "Building frontend image..." -ForegroundColor Gray
docker build -t "${Registry}/${ImagePrefix}/frontend:${ImageTag}" ./frontend

Write-Host "✓ Images built successfully" -ForegroundColor Green
Write-Host ""

# Step 2: Push Images (optional)
$pushImages = Read-Host "Push images to registry? (y/n)"
if ($pushImages -eq "y" -or $pushImages -eq "Y") {
    Write-Host "Step 2: Pushing Docker Images..." -ForegroundColor Yellow
    docker push "${Registry}/${ImagePrefix}/backend:${ImageTag}"
    docker push "${Registry}/${ImagePrefix}/frontend:${ImageTag}"
    Write-Host "✓ Images pushed successfully" -ForegroundColor Green
} else {
    Write-Host "Skipping image push" -ForegroundColor Gray
}
Write-Host ""

# Step 3: Update Helm Values
Write-Host "Step 3: Updating Helm Values..." -ForegroundColor Yellow
$valuesFile = "helm-charts\app-chart\values-${Environment}.yaml"

if (-not (Test-Path $valuesFile)) {
    Write-Host "Error: Values file $valuesFile not found" -ForegroundColor Red
    exit 1
}

# Read file line by line and update
$lines = Get-Content $valuesFile
$newLines = @()
$backendImageNext = $false
$frontendImageNext = $false

foreach ($line in $lines) {
    if ($line -match '^backend:') {
        $backendImageNext = $false
        $newLines += $line
    }
    elseif ($line -match '^\s+image:') {
        if ($newLines[-1] -match '^backend:') {
            $backendImageNext = $true
        }
        elseif ($newLines[-1] -match '^frontend:') {
            $frontendImageNext = $true
        }
        $newLines += $line
    }
    elseif ($backendImageNext -and $line -match '^\s+repository:') {
        $newLines += "    repository: ${Registry}/${ImagePrefix}/backend"
        $backendImageNext = $false
    }
    elseif ($frontendImageNext -and $line -match '^\s+repository:') {
        $newLines += "    repository: ${Registry}/${ImagePrefix}/frontend"
        $frontendImageNext = $false
    }
    elseif ($line -match '^\s+tag:\s+alpine') {
        $newLines += "    tag: ${ImageTag}"
    }
    else {
        $newLines += $line
    }
}

# Write back to file
Set-Content -Path $valuesFile -Value $newLines

Write-Host "✓ Helm values updated" -ForegroundColor Green
Write-Host ""

# Step 4: Commit and Push to Git
$commitGit = Read-Host "Commit and push changes to Git? (y/n)"
if ($commitGit -eq "y" -or $commitGit -eq "Y") {
    Write-Host "Step 4: Committing and Pushing to Git..." -ForegroundColor Yellow
    git add $valuesFile
    $commitMessage = "Deploy: Update ${Environment} images to ${ImageTag}"
    git commit -m $commitMessage 2>&1 | Out-Null
    if ($LASTEXITCODE -eq 0) {
        git push origin main 2>&1 | Out-Null
        Write-Host "✓ Changes pushed to Git" -ForegroundColor Green
    } else {
        Write-Host "No changes to commit" -ForegroundColor Gray
    }
} else {
    Write-Host "Skipping Git commit/push" -ForegroundColor Gray
}
Write-Host ""

# Step 5: Sync ArgoCD (optional)
$syncArgoCD = Read-Host "Sync ArgoCD application? (y/n)"
if ($syncArgoCD -eq "y" -or $syncArgoCD -eq "Y") {
    Write-Host "Step 5: Syncing ArgoCD Application..." -ForegroundColor Yellow
    
    # Check if argocd CLI is available
    $argocdAvailable = $false
    try {
        $null = argocd version --client --short 2>&1
        if ($LASTEXITCODE -eq 0) {
            $argocdAvailable = $true
        }
    } catch {
        $argocdAvailable = $false
    }
    
    if (-not $argocdAvailable) {
        Write-Host "ArgoCD CLI not found. Install it or sync manually from UI." -ForegroundColor Red
        Write-Host "You can sync from ArgoCD UI or use: kubectl port-forward svc/argocd-server -n argocd 8080:80" -ForegroundColor Yellow
    } else {
        $appName = "app-${Environment}"
        Write-Host "Syncing ${appName}..." -ForegroundColor Gray
        $null = argocd app sync $appName --prune 2>&1
        if ($LASTEXITCODE -eq 0) {
            $null = argocd app wait $appName --timeout 300 2>&1
            Write-Host "✓ ArgoCD sync completed" -ForegroundColor Green
        } else {
            Write-Host "Sync failed - check ArgoCD connection" -ForegroundColor Yellow
        }
    }
} else {
    Write-Host "Skipping ArgoCD sync (ArgoCD will auto-sync if enabled)" -ForegroundColor Gray
}
Write-Host ""

Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "Deployment Complete! ✓" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "1. Check ArgoCD UI for sync status"
Write-Host "2. Monitor application pods: kubectl get pods -n ${Environment}"
Write-Host "3. Check application logs if needed"
Write-Host ""
