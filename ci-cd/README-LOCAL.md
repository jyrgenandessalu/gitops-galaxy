# Local CI/CD Deployment (Without Gitea Actions)

Since Gitea Actions may not be enabled on your instance, use these local deployment scripts instead.

## Quick Start

### Windows PowerShell

```powershell
# Navigate to project root
cd C:\Users\Jürgen\gitops-galaxy

# Run deployment script
.\ci-cd\deploy-local.ps1 -Environment development -ImageTag 1.0.1
```

### Linux/Mac

```bash
# Navigate to project root
cd /path/to/gitops-galaxy

# Make script executable
chmod +x ci-cd/deploy-local.sh

# Run deployment script
./ci-cd/deploy-local.sh development 1.0.1
```

## What the Script Does

1. **Builds** Docker images for backend and frontend
2. **Optionally pushes** images to registry
3. **Updates** Helm values files with new image tags
4. **Commits and pushes** changes to Git
5. **Optionally syncs** ArgoCD application

## Manual Steps (If Script Doesn't Work)

### 1. Build Images

```powershell
# Build backend
docker build -t gitops-galaxy/backend:1.0.1 ./backend

# Build frontend
docker build -t gitops-galaxy/frontend:1.0.1 ./frontend
```

### 2. Update Helm Values

Edit `helm-charts/app-chart/values-dev.yaml`:

```yaml
backend:
  image:
    repository: gitops-galaxy/backend
    tag: 1.0.1

frontend:
  image:
    repository: gitops-galaxy/frontend
    tag: 1.0.1
```

### 3. Commit and Push

```powershell
git add helm-charts/app-chart/values-dev.yaml
git commit -m "Deploy: Update images to 1.0.1"
git push origin main
```

### 4. Sync ArgoCD

ArgoCD will auto-sync if enabled, or sync manually:

```powershell
# Port forward to ArgoCD
kubectl port-forward svc/argocd-server -n argocd 8080:80

# In another terminal, sync
argocd login localhost:8080 --insecure
argocd app sync app-development
```

## Alternative: Enable Gitea Actions

If you want to use the automated CI/CD pipeline:

1. **Check with your Gitea administrator** if Actions are enabled
2. **Enable Actions** in Gitea instance settings (if you have admin access)
3. **Configure secrets** in repository or user settings
4. **Use the workflow files** in `.gitea/workflows/`

## Summary

For now, use the local deployment scripts. They provide the same functionality as the CI/CD pipeline but run manually. Once Gitea Actions are enabled, you can switch to the automated workflow.

