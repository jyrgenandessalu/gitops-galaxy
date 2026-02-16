# Simple Local Deployment Script for Windows PowerShell
# This script updates Helm values and commits to Git

param(
    [string]$Environment = "development",
    [string]$ImageTag = "1.0.1",
    [string]$Registry = "docker.io",
    [string]$ImagePrefix = "gitops-galaxy"
)

Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "GitOps Galaxy - Simple Deployment" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Environment: $Environment"
Write-Host "Image Tag: $ImageTag"
Write-Host ""

# Step 1: Update Helm Values File
Write-Host "Updating Helm values file..." -ForegroundColor Yellow
# Map environment names to file names
$envMap = @{
    "development" = "dev"
    "staging" = "staging"
    "production" = "prod"
}
$envSuffix = $envMap[$Environment]
if (-not $envSuffix) {
    $envSuffix = $Environment.ToLower()
}
$valuesFile = "helm-charts\app-chart\values-${envSuffix}.yaml"

if (-not (Test-Path $valuesFile)) {
    Write-Host "Error: Values file $valuesFile not found" -ForegroundColor Red
    exit 1
}

# Read file line by line
$lines = Get-Content $valuesFile
$newLines = @()
$backendRepo = "${Registry}/${ImagePrefix}/backend"
$frontendRepo = "${Registry}/${ImagePrefix}/frontend"

foreach ($line in $lines) {
    if ($line -match '^\s+repository:\s+nginx') {
        # Check if we're in backend or frontend section
        $isBackend = $false
        $isFrontend = $false
        $lineIndex = [array]::IndexOf($lines, $line)
        
        # Look backwards to find if we're in backend or frontend
        for ($i = $lineIndex - 1; $i -ge 0; $i--) {
            if ($lines[$i] -match '^backend:') {
                $isBackend = $true
                break
            }
            if ($lines[$i] -match '^frontend:') {
                $isFrontend = $true
                break
            }
        }
        
        if ($isBackend) {
            $newLines += "    repository: $backendRepo"
        }
        elseif ($isFrontend) {
            $newLines += "    repository: $frontendRepo"
        }
        else {
            $newLines += $line
        }
    }
    elseif ($line -match '^\s+tag:\s+alpine') {
        $newLines += "    tag: $ImageTag"
    }
    else {
        $newLines += $line
    }
}

# Write back
Set-Content -Path $valuesFile -Value $newLines

Write-Host "Helm values updated" -ForegroundColor Green
Write-Host ""

# Step 2: Commit and Push
$commit = Read-Host "Commit and push to Git? (y/n)"
if ($commit -eq "y" -or $commit -eq "Y") {
    Write-Host "Committing and pushing..." -ForegroundColor Yellow
    git add $valuesFile
    $commitMsg = "Deploy: Update ${Environment} images to ${ImageTag}"
    git commit -m $commitMsg
    git push origin main
    Write-Host "Changes pushed to Git" -ForegroundColor Green
    Write-Host ""
    Write-Host "ArgoCD will auto-sync if enabled, or sync manually from UI" -ForegroundColor Yellow
}
else {
    Write-Host "Skipped Git commit/push" -ForegroundColor Gray
}

Write-Host ""
Write-Host "Deployment configuration updated!" -ForegroundColor Green
