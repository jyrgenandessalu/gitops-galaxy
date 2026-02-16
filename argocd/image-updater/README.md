# ArgoCD Image Updater

ArgoCD Image Updater automatically updates container images in your Git repository when new versions are available.

## Overview

ArgoCD Image Updater:
- Monitors container registries for new image versions
- Updates image tags in your Git repository (Git write-back)
- Only updates patch versions (e.g., 1.0.1 → 1.0.2)
- Ignores minor (1.0.0 → 1.1.0) and major (1.0.0 → 2.0.0) updates
- Works with semantic versioning

## Prerequisites

- ArgoCD installed and running
- Git repository accessible
- Git credentials for write-back
- Container registry access (Docker Hub, etc.)

## Installation

### 1. Add ArgoCD Helm Repository (if not already added)

```bash
helm repo add argo https://argoproj.github.io/argo-helm
helm repo update
```

### 2. Create Git Credentials Secret

Create a secret with your Git credentials for write-back:

```bash
# For HTTPS with username/password
kubectl create secret generic git-creds \
  --from-literal=username=your-username \
  --from-literal=password=your-git-token \
  -n argocd

# Or for Gitea
kubectl create secret generic git-creds \
  --from-literal=username=jurgenandessalu \
  --from-literal=password=your-gitea-token \
  -n argocd
```

**Note:** Use a Git token/password, not your account password. For Gitea, create a token in Settings → Applications → Generate New Token.

### 3. Install ArgoCD Image Updater

```bash
helm install argocd-image-updater argo/argocd-image-updater \
  -f values-argocd-image-updater.yaml \
  -n argocd
```

### 4. Wait for Image Updater to be Ready

```bash
kubectl wait --for=condition=ready pod \
  -l app.kubernetes.io/name=argocd-image-updater \
  -n argocd \
  --timeout=300s

kubectl get pods -n argocd | grep image-updater
```

### 5. Create ArgoCD User for Image Updater

Image Updater needs an ArgoCD user with appropriate permissions:

```bash
# Apply the RBAC configuration
kubectl apply -f argocd-image-updater-rbac.yaml
```

## Configuration

### Configure Application for Image Updates

Add annotations to your ArgoCD Application or Helm values to enable image updates:

**Option 1: In ArgoCD Application YAML**

Add to `argocd/applications/app-development.yaml`:

```yaml
metadata:
  annotations:
    argocd-image-updater.argoproj.io/image-list: backend=backend,frontend=frontend
    argocd-image-updater.argoproj.io/backend.update-strategy: semver
    argocd-image-updater.argoproj.io/backend.allow-tags: regexp:^v?([0-9]+)\.([0-9]+)\.([0-9]+)$
    argocd-image-updater.argoproj.io/backend.ignore-tags: regexp:^v?([0-9]+)\.([0-9]+)\.0$,regexp:^v?([0-9]+)\.0\.0$
    argocd-image-updater.argoproj.io/frontend.update-strategy: semver
    argocd-image-updater.argoproj.io/frontend.allow-tags: regexp:^v?([0-9]+)\.([0-9]+)\.([0-9]+)$
    argocd-image-updater.argoproj.io/frontend.ignore-tags: regexp:^v?([0-9]+)\.([0-9]+)\.0$,regexp:^v?([0-9]+)\.0\.0$
    argocd-image-updater.argoproj.io/write-back-method: git
    argocd-image-updater.argoproj.io/git-branch: argocd-image-updater
```

**Option 2: In Helm Values**

Add to your `values.yaml` or environment-specific values:

```yaml
annotations:
  argocd-image-updater.argoproj.io/image-list: backend=backend,frontend=frontend
  argocd-image-updater.argoproj.io/backend.update-strategy: semver
  argocd-image-updater.argoproj.io/frontend.update-strategy: semver
  argocd-image-updater.argoproj.io/write-back-method: git
```

## How It Works

1. **Image Updater monitors** container registries for new image versions
2. **When a new patch version is found** (e.g., 1.0.1 → 1.0.2), it:
   - Updates the image tag in your Git repository
   - Creates a commit on the `argocd-image-updater` branch
   - ArgoCD detects the change and syncs the application

## Testing

### Test Image Update

1. Push a new image with a patch version:
   ```bash
   docker tag backend:latest backend:1.0.1
   docker push backend:1.0.1
   ```

2. Wait for Image Updater to detect it (check interval is 2 minutes)

3. Check Image Updater logs:
   ```bash
   kubectl logs -l app.kubernetes.io/name=argocd-image-updater -n argocd -f
   ```

4. Verify Git repository was updated:
   - Check the `argocd-image-updater` branch
   - Should see updated image tags in values files

5. Verify ArgoCD synced the changes:
   - Check ArgoCD UI for sync status
   - Application should show new image version

## Troubleshooting

### Image Updater not detecting images

```bash
# Check Image Updater logs
kubectl logs -l app.kubernetes.io/name=argocd-image-updater -n argocd

# Check if annotations are correct
kubectl get application app-development -n argocd -o yaml | grep image-updater
```

### Git write-back failing

```bash
# Check Git credentials secret
kubectl get secret git-creds -n argocd

# Check Image Updater logs for Git errors
kubectl logs -l app.kubernetes.io/name=argocd-image-updater -n argocd | grep -i git
```

### Images not updating

- Verify image tags follow semantic versioning
- Check `allowTags` and `ignoreTags` configuration
- Ensure patch versions are being used (not minor/major)

## Uninstalling

```bash
helm uninstall argocd-image-updater -n argocd
```

## References

- [ArgoCD Image Updater Documentation](https://argocd-image-updater.readthedocs.io/)
- [Image Updater Helm Chart](https://github.com/argoproj/argo-helm/tree/main/charts/argocd-image-updater)

