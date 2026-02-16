# GitOps Galaxy - Complete Documentation

## Table of Contents

1. [Project Overview](#project-overview)
2. [Architecture](#architecture)
3. [Quick Start](#quick-start)
4. [Components](#components)
5. [Deployment Guide](#deployment-guide)
6. [Configuration](#configuration)
7. [CI/CD Pipeline](#cicd-pipeline)
8. [Troubleshooting](#troubleshooting)
9. [References](#references)

---

## Project Overview

**GitOps Galaxy** is a complete GitOps-based Kubernetes deployment project demonstrating modern DevOps practices using:

- **Helm** - Kubernetes package manager for application deployment
- **ArgoCD** - GitOps continuous delivery tool
- **ArgoCD Image Updater** - Automated container image updates
- **Multi-environment support** - Development, Staging, and Production

### Key Features

✅ Helm charts for application packaging  
✅ ArgoCD for GitOps-based continuous delivery  
✅ Automated image updates with semantic versioning  
✅ Multi-environment management (dev/staging/prod)  
✅ CI/CD pipeline integration  
✅ Rollback mechanism  
✅ Resource quotas and limit ranges  
✅ Database deployment with persistence  

---

## Architecture

```
┌─────────────────────────────────────────────────────────┐
│                    Git Repository                        │
│  (Helm Charts, Values Files, ArgoCD Applications)       │
└────────────────────┬────────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────────────┐
│                    ArgoCD                                │
│  • Monitors Git repository                              │
│  • Syncs applications to cluster                        │
│  • Detects drift                                         │
└────────────────────┬────────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────────────┐
│              Kubernetes Cluster                          │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐ │
│  │ Development  │  │   Staging    │  │  Production   │ │
│  │  Namespace   │  │  Namespace   │  │  Namespace    │ │
│  └──────────────┘  └──────────────┘  └──────────────┘ │
│  ┌──────────────────────────────────────────────────┐  │
│  │         Database Namespace (PostgreSQL)          │  │
│  └──────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────┘
```

### Workflow

1. **Developer** pushes code to Git
2. **CI/CD Pipeline** builds Docker images and pushes to registry
3. **CI/CD Pipeline** updates Helm values files in Git
4. **ArgoCD** detects Git changes
5. **ArgoCD** syncs applications to Kubernetes cluster
6. **ArgoCD Image Updater** monitors for new images and updates Git

---

## Quick Start

### Prerequisites

- Kubernetes cluster (Minikube, kind, or cloud)
- Helm 3.x
- kubectl configured
- Git repository access

### Installation Steps

1. **Deploy Database**
   ```bash
   cd database
   ./deploy.sh  # or deploy.ps1 on Windows
   ```

2. **Install ArgoCD**
   ```bash
   cd argocd
   ./deploy.sh  # or deploy.ps1 on Windows
   ```

3. **Deploy Multi-Environment Setup**
   ```bash
   cd argocd/namespaces
   ./deploy.sh  # or deploy.ps1 on Windows
   ```

4. **Create ArgoCD Applications**
   ```bash
   kubectl apply -f argocd/applications/app-development.yaml
   kubectl apply -f argocd/applications/app-staging.yaml
   kubectl apply -f argocd/applications/app-production.yaml
   ```

5. **Access ArgoCD UI**
   ```bash
   kubectl port-forward svc/argocd-server -n argocd 8080:80
   # Access at: http://localhost:8080
   # Username: admin
   # Password: (get from secret)
   ```

---

## Components

### 1. Helm Charts

**Location**: `helm-charts/app-chart/`

- **Chart.yaml** - Chart metadata
- **values.yaml** - Default values
- **values-dev.yaml** - Development environment values
- **values-staging.yaml** - Staging environment values
- **values-prod.yaml** - Production environment values
- **templates/** - Kubernetes resource templates

**Deploy with Helm:**
```bash
helm install my-app ./helm-charts/app-chart -f ./helm-charts/app-chart/values-dev.yaml
```

### 2. ArgoCD

**Location**: `argocd/`

- **values-argocd.yaml** - ArgoCD Helm chart values
- **applications/** - ArgoCD Application CRDs
- **rbac/** - RBAC configuration
- **image-updater/** - Image Updater configuration
- **namespaces/** - Multi-environment namespace setup

**Key Features:**
- Automated sync with self-healing
- Safe resource deletion (PruneLast)
- Continuous reconciliation
- Drift detection

### 3. Database

**Location**: `database/`

- **values-postgresql.yaml** - PostgreSQL Helm chart values
- **job-test-connection.yaml** - Database connection test job
- **namespace.yaml** - Database namespace

**Deployed using**: Bitnami PostgreSQL Helm chart

### 4. CI/CD Pipeline

**Location**: `ci-cd/`

- **.github/workflows/deploy.yml** - GitHub Actions workflow
- **.gitea/workflows/deploy.yml** - Gitea Actions workflow
- **scripts/** - Deployment scripts
  - `update-helm-values.sh` - Update Helm values
  - `argocd-sync.sh` - Sync ArgoCD applications
  - `rollback.sh` - Rollback mechanism

---

## Deployment Guide

### Database Deployment

See [database/README.md](database/README.md) for detailed instructions.

**Quick deploy:**
```bash
cd database
helm repo add bitnami https://charts.bitnami.com/bitnami
helm install postgresql bitnami/postgresql -f values-postgresql.yaml -n database --create-namespace
```

### ArgoCD Deployment

See [argocd/README.md](argocd/README.md) for detailed instructions.

**Quick deploy:**
```bash
cd argocd
helm repo add argo https://argoproj.github.io/argo-helm
helm install argocd argo/argo-cd -f values-argocd.yaml -n argocd --create-namespace
```

### Application Deployment

Applications are managed by ArgoCD. Create Application resources:

```bash
kubectl apply -f argocd/applications/app-development.yaml
kubectl apply -f argocd/applications/app-staging.yaml
kubectl apply -f argocd/applications/app-production.yaml
```

ArgoCD will automatically:
- Monitor Git repository
- Sync applications when changes are detected
- Maintain desired state

---

## Configuration

### Environment-Specific Values

Each environment has its own values file:

- **Development** (`values-dev.yaml`): Minimal resources, single replica
- **Staging** (`values-staging.yaml`): Medium resources, 2 frontend replicas
- **Production** (`values-prod.yaml`): Full resources, multiple replicas, resource limits

### Resource Quotas

Resource quotas are configured per environment in `argocd/namespaces/resource-quotas.yaml`:

- **Development**: 2 CPU, 4Gi memory
- **Staging**: 4 CPU, 8Gi memory
- **Production**: 8 CPU, 16Gi memory

### Limit Ranges

Default resource limits for containers are set in `argocd/namespaces/limit-ranges.yaml`.

### ArgoCD Sync Options

Configured in Application CRDs:

- **CreateNamespace=true** - Auto-create namespaces
- **PrunePropagationPolicy=foreground** - Safe deletion
- **PruneLast=true** - Delete resources last
- **RespectIgnoreDifferences=true** - Ignore specified fields

### Image Updater Configuration

Configured in `argocd/image-updater/values-argocd-image-updater.yaml`:

- **Update strategy**: Semantic versioning
- **Allow tags**: Patch versions only (e.g., v1.0.1 → v1.0.2)
- **Ignore tags**: Minor and major versions (e.g., v1.1.0, v2.0.0)
- **Write-back method**: Git (updates Git repository)

---

## CI/CD Pipeline

See [ci-cd/README.md](ci-cd/README.md) for detailed documentation.

### Workflow

1. **Build** - Build Docker images
2. **Push** - Push images to registry
3. **Update Git** - Update Helm values files with new image tags
4. **Sync ArgoCD** - Trigger ArgoCD sync
5. **Monitor** - Monitor deployment status
6. **Rollback** - Rollback on failure

### Local Deployment

Use the local deployment script:

```powershell
# Windows
.\ci-cd\deploy-local-simple.ps1 -Environment development -ImageTag 1.0.1

# Linux/Mac
./ci-cd/deploy-local.sh development 1.0.1
```

### Rollback

Rollback to previous version:

```bash
# Using Git revert
git revert HEAD --no-edit
git push origin main

# ArgoCD will automatically sync to the reverted commit
```

---

## Troubleshooting

### ArgoCD Application Not Syncing

```bash
# Check application status
kubectl get application app-development -n argocd

# Force refresh
kubectl annotate application app-development -n argocd argocd.argoproj.io/refresh=hard --overwrite

# Check logs
kubectl logs -l app.kubernetes.io/name=argocd-application-controller -n argocd
```

### Pods Not Starting

```bash
# Check pod status
kubectl get pods -n development

# Check pod logs
kubectl logs <pod-name> -n development

# Check pod events
kubectl describe pod <pod-name> -n development
```

### Database Connection Issues

```bash
# Test database connection
kubectl apply -f database/job-test-connection.yaml -n database
kubectl logs job/postgresql-test-connection -n database

# Check database credentials
kubectl get secret postgresql -n database -o jsonpath='{.data.password}' | base64 -d
```

### Image Pull Errors

```bash
# Check image pull secrets
kubectl get secrets -n development

# Verify image exists in registry
docker pull <image-name>:<tag>

# Check pod events for ImagePullBackOff
kubectl describe pod <pod-name> -n development
```

---

## References

### Documentation Files

- [README.md](README.md) - Project overview and quick start
- [PROJECT_CONTEXT.md](PROJECT_CONTEXT.md) - Project context and concepts
- [PROJECT_ROADMAP.md](PROJECT_ROADMAP.md) - Implementation roadmap
- [MIGRATION_ANALYSIS.md](MIGRATION_ANALYSIS.md) - Migration details
- [REVIEW.md](REVIEW.md) - Complete requirements checklist

### Component Documentation

- [argocd/README.md](argocd/README.md) - ArgoCD setup and configuration
- [database/README.md](database/README.md) - Database deployment guide
- [ci-cd/README.md](ci-cd/README.md) - CI/CD pipeline documentation

### External Resources

- [Helm Documentation](https://helm.sh/docs/)
- [ArgoCD Documentation](https://argo-cd.readthedocs.io/)
- [ArgoCD Image Updater](https://argocd-image-updater.readthedocs.io/)
- [Kubernetes Documentation](https://kubernetes.io/docs/)
- [Bitnami PostgreSQL Chart](https://github.com/bitnami/charts/tree/main/bitnami/postgresql)

---

## Project Status

✅ **Completed Phases:**
- Phase 1: Helm Chart Creation
- Phase 2: Database Deployment
- Phase 3: ArgoCD Installation & Configuration
- Phase 4: ArgoCD Application Management
- Phase 5: ArgoCD Image Updater
- Phase 6: CI/CD Integration
- Phase 7: Multi-Environment Setup

🚧 **Optional Features:**
- Phase 8: Advanced Features (Vault integration, monitoring, etc.)

---

## Support

For issues or questions:
1. Check the troubleshooting section
2. Review component-specific README files
3. Check ArgoCD UI for application status
4. Review Kubernetes events and logs

---

**Last Updated**: January 2026  
**Project Version**: 1.0.0

