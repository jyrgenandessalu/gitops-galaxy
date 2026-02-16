# CI/CD Pipeline for GitOps Galaxy

This directory contains CI/CD pipeline configurations and scripts for automated builds, deployments, and ArgoCD integration.

## Overview

The CI/CD pipeline:
1. **Builds** Docker images for backend and frontend
2. **Pushes** images to container registry
3. **Updates** Git repository with new image tags
4. **Syncs** ArgoCD applications
5. **Monitors** deployment status
6. **Rolls back** on failure

## Pipeline Workflow

### GitHub Actions / Gitea Actions

The main pipeline is defined in `.github/workflows/deploy.yml`:

**Jobs:**
1. **build** - Builds and pushes Docker images
2. **update-git** - Updates Helm values files with new image tags
3. **argocd-sync** - Syncs ArgoCD applications
4. **monitor-deployment** - Monitors deployment status
5. **rollback** - Rolls back on failure

### Triggers

- **Push to main** - Automatic deployment
- **Pull Request** - Build and test only (no deployment)
- **Manual dispatch** - Manual deployment with environment selection

## Setup

### 1. Configure Secrets

In your Git repository (Gitea/GitHub), add the following secrets:

**Docker Registry:**
- `DOCKER_USERNAME` - Docker Hub or registry username
- `DOCKER_PASSWORD` - Docker Hub or registry password/token

**ArgoCD:**
- `ARGOCD_SERVER` - ArgoCD server URL (e.g., `localhost:8080` or `argocd.example.com`)
- `ARGOCD_USERNAME` - ArgoCD username (e.g., `admin`)
- `ARGOCD_PASSWORD` - ArgoCD password

**Git:**
- `GITEA_TOKEN` - Gitea access token with repo write permissions

### 2. Update Configuration

Edit `.github/workflows/deploy.yml` and update:

```yaml
env:
  REGISTRY: docker.io  # Your container registry
  IMAGE_PREFIX: gitops-galaxy  # Your image prefix
```

### 3. Kubernetes Access (Optional)

If you need kubectl access in the pipeline, configure:

- `KUBECONFIG` - Base64 encoded kubeconfig file
- Or use service account tokens

## Usage

### Automatic Deployment

Push to `main` branch:
```bash
git push origin main
```

The pipeline will:
1. Build images
2. Update Git
3. Sync ArgoCD
4. Monitor deployment

### Manual Deployment

1. Go to Actions tab in your repository
2. Select "Build and Deploy" workflow
3. Click "Run workflow"
4. Select environment and image tag
5. Click "Run workflow"

### Rollback

If deployment fails, the pipeline automatically:
1. Detects failure
2. Rolls back to previous revision
3. Reports rollback status

## Scripts

### update-helm-values.sh

Updates Helm values files with new image tags.

```bash
./scripts/update-helm-values.sh development \
  docker.io/gitops-galaxy/backend:1.0.1 \
  docker.io/gitops-galaxy/frontend:1.0.1
```

### argocd-sync.sh

Syncs ArgoCD application.

```bash
export ARGOCD_SERVER="localhost:8080"
export ARGOCD_USERNAME="admin"
export ARGOCD_PASSWORD="your-password"
./scripts/argocd-sync.sh development
```

### rollback.sh

Rolls back ArgoCD application.

```bash
export ARGOCD_SERVER="localhost:8080"
export ARGOCD_USERNAME="admin"
export ARGOCD_PASSWORD="your-password"
./scripts/rollback.sh development
```

## Pipeline Flow

```
Code Push
    ↓
Build Images
    ↓
Push to Registry
    ↓
Update Git (Helm values)
    ↓
ArgoCD Detects Change
    ↓
ArgoCD Syncs Application
    ↓
Monitor Deployment
    ↓
Success ✅ or Rollback 🔄
```

## Integration with ArgoCD

The pipeline integrates with ArgoCD by:

1. **Updating Git** - Changes trigger ArgoCD sync (if auto-sync enabled)
2. **Manual Sync** - Pipeline can trigger ArgoCD sync via CLI
3. **Monitoring** - Pipeline checks ArgoCD application status
4. **Rollback** - Pipeline uses ArgoCD rollback functionality

## Troubleshooting

### Images not building

- Check Docker registry credentials
- Verify Dockerfile paths
- Check build logs

### Git update failing

- Verify GITEA_TOKEN has write permissions
- Check branch protection rules
- Verify file paths

### ArgoCD sync failing

- Check ArgoCD server accessibility
- Verify ArgoCD credentials
- Check application status in ArgoCD UI

### Rollback not working

- Verify ArgoCD has revision history
- Check ArgoCD permissions
- Verify application exists

## Best Practices

1. **Use semantic versioning** for image tags
2. **Test in development** before staging/production
3. **Monitor deployments** after sync
4. **Keep rollback enabled** for production
5. **Use branch protection** for main branch
6. **Review changes** before merging

## References

- [GitHub Actions Documentation](https://docs.github.com/en/actions)
- [Gitea Actions Documentation](https://docs.gitea.com/usage/actions/overview)
- [ArgoCD CLI Documentation](https://argo-cd.readthedocs.io/en/stable/user-guide/commands/argocd/)

