# ArgoCD Installation and Configuration

This directory contains configuration files for deploying ArgoCD using Helm.

## Overview

ArgoCD is a declarative, GitOps continuous delivery tool for Kubernetes. It ensures that the desired state of your application (defined in Git) is always in sync with the actual state running in the cluster.

## Prerequisites

- Kubernetes cluster running
- Helm 3.x installed
- kubectl configured to access your cluster

## Installation Steps

### 1. Add ArgoCD Helm Repository

```bash
helm repo add argo https://argoproj.github.io/argo-helm
helm repo update
```

### 2. Create ArgoCD Namespace

```bash
kubectl create namespace argocd
```

### 3. Install ArgoCD

```bash
helm install argocd argo/argo-cd \
  -f values-argocd.yaml \
  -n argocd \
  --create-namespace
```

### 4. Wait for ArgoCD to be Ready

```bash
# Wait for all pods to be ready
kubectl wait --for=condition=ready pod \
  -l app.kubernetes.io/name=argocd-server \
  -n argocd \
  --timeout=300s

# Check all ArgoCD pods
kubectl get pods -n argocd
```

### 5. Get ArgoCD Admin Password

```bash
# Get the initial admin password
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d && echo
```

**Note:** On Windows PowerShell, use:
```powershell
$password = kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}"
[System.Text.Encoding]::UTF8.GetString([System.Convert]::FromBase64String($password))
```

### 6. Access ArgoCD UI

**Option A: Port Forward (Recommended for local development)**

```bash
# Port forward to ArgoCD server
kubectl port-forward svc/argocd-server -n argocd 8080:443

# Access at: https://localhost:8080
# Username: admin
# Password: (from step 5)
```

**Note:** Since we enabled `--insecure` mode, you can also access via HTTP:
```bash
kubectl port-forward svc/argocd-server -n argocd 8080:80
# Access at: http://localhost:8080
```

**Option B: NodePort (if enabled in values)**

```bash
# Get Minikube IP
minikube ip

# Access at: http://<minikube-ip>:30080
```

**Option C: Ingress (if enabled in values)**

```bash
# Add to /etc/hosts (Linux/Mac) or C:\Windows\System32\drivers\etc\hosts (Windows)
# <minikube-ip> argocd.local

# Access at: http://argocd.local
```

### 7. Install ArgoCD CLI (Optional but Recommended)

**Windows:**
```powershell
# Using Chocolatey
choco install argocd

# Or download from: https://github.com/argoproj/argo-cd/releases
```

**Linux/Mac:**
```bash
# Download and install
curl -sSL -o /usr/local/bin/argocd https://github.com/argoproj/argo-cd/releases/latest/download/argocd-linux-amd64
chmod +x /usr/local/bin/argocd
```

**Login via CLI:**
```bash
# Port forward first (in another terminal)
kubectl port-forward svc/argocd-server -n argocd 8080:443

# Login
argocd login localhost:8080 --insecure --username admin --password <password>
```

## Configuration

### Git Repository Connection

ArgoCD needs access to your Git repository. You can configure this via:

1. **UI**: Settings → Repositories → Connect Repo
2. **CLI**: `argocd repo add <repo-url>`
3. **ConfigMap/Secret**: See `config/argocd-config.yaml`

### RBAC Configuration

RBAC is configured in `rbac/argocd-rbac.yaml`. Apply it after installation:

```bash
kubectl apply -f rbac/argocd-rbac.yaml
```

## Troubleshooting

### Pods not starting

```bash
# Check pod logs
kubectl logs -l app.kubernetes.io/name=argocd-server -n argocd

# Check pod events
kubectl describe pod -l app.kubernetes.io/name=argocd-server -n argocd
```

### Can't access UI

```bash
# Check service
kubectl get svc argocd-server -n argocd

# Check endpoints
kubectl get endpoints argocd-server -n argocd

# Verify port-forward
kubectl port-forward svc/argocd-server -n argocd 8080:443
```

### Forgot admin password

```bash
# Reset admin password
kubectl -n argocd patch secret argocd-secret \
  -p '{"stringData": {"admin.password": "$(htpasswd -bnBC 10 "" <new-password> | tr -d '\n')"}}'

# Or delete the initial admin secret to regenerate
kubectl delete secret argocd-initial-admin-secret -n argocd
```

## Upgrading

```bash
helm upgrade argocd argo/argo-cd \
  -f values-argocd.yaml \
  -n argocd
```

## Uninstalling

```bash
# Uninstall Helm release
helm uninstall argocd -n argocd

# Delete namespace (removes all resources)
kubectl delete namespace argocd
```

## Next Steps

After ArgoCD is installed:

1. Configure Git repository connection
2. Set up RBAC (see `rbac/argocd-rbac.yaml`)
3. Create ArgoCD Applications (see `applications/`)
4. Configure ArgoCD Image Updater

## References

- [ArgoCD Documentation](https://argo-cd.readthedocs.io/)
- [ArgoCD Helm Chart](https://github.com/argoproj/argo-helm/tree/main/charts/argo-cd)
- [ArgoCD Best Practices](https://argo-cd.readthedocs.io/en/stable/user-guide/best_practices/)

