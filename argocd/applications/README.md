# ArgoCD Applications

This directory contains ArgoCD Application CRDs for managing deployments across different environments.

## Overview

ArgoCD Applications define what should be deployed, where it should be deployed, and how it should be synced. Each environment (development, staging, production) has its own Application resource.

## Application Files

- `app-development.yaml` - Development environment
- `app-staging.yaml` - Staging environment  
- `app-production.yaml` - Production environment

## Configuration

Before applying these Applications, update the following in each file:

1. **Git Repository URL**: Replace `https://github.com/your-username/gitops-galaxy.git` with your actual repository URL
2. **Target Revision**: Update `main` to match your default branch (could be `master`, `main`, etc.)

## Deployment

### Option 1: Apply via kubectl

```bash
# Apply all applications
kubectl apply -f argocd/applications/

# Or apply individually
kubectl apply -f argocd/applications/app-development.yaml
kubectl apply -f argocd/applications/app-staging.yaml
kubectl apply -f argocd/applications/app-production.yaml
```

### Option 2: Create via ArgoCD UI

1. Click "CREATE APPLICATION" in the ArgoCD UI
2. Fill in the application details
3. Or use the "EDIT AS YAML" option and paste the Application YAML

### Option 3: Use ArgoCD CLI

```bash
# Login to ArgoCD first
argocd login localhost:8080 --insecure

# Create application
argocd app create -f argocd/applications/app-development.yaml
```

## Sync Options Explained

### Automated Sync
- `prune: true` - Delete resources when removed from Git
- `selfHeal: true` - Automatically sync when drift is detected
- `allowEmpty: false` - Don't allow empty syncs

### Sync Options
- `CreateNamespace=true` - Create namespace if it doesn't exist
- `PrunePropagationPolicy=foreground` - Wait for resources to be deleted
- `PruneLast=true` - Delete old resources only after new ones are deployed
- `RespectIgnoreDifferences=true` - Respect fields marked to ignore

## Verification

After applying, check the Application status:

```bash
# List all applications
kubectl get applications -n argocd

# Get detailed status
kubectl get application app-development -n argocd -o yaml

# Check in ArgoCD UI
# Applications should appear in the UI with their sync status
```

## Troubleshooting

### Application shows "Unknown" status

- Check if the Git repository is accessible
- Verify the repository URL and branch name
- Check repository credentials in ArgoCD Settings

### Application shows "OutOfSync"

- This is normal if you've made changes in Git
- Click "SYNC" in the UI or run: `argocd app sync app-development`

### Application fails to sync

- Check application logs: `kubectl logs -l app.kubernetes.io/name=argocd-application-controller -n argocd`
- Verify Helm chart path is correct
- Check if values files exist in the repository

## Next Steps

After Applications are created:

1. Configure Git repository connection in ArgoCD (if not already done)
2. Test sync functionality
3. Set up ArgoCD Image Updater for automated image updates
4. Configure CI/CD pipeline to trigger ArgoCD syncs

