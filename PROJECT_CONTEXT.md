# GitOps Galaxy - Project Context

## Project Overview

**GitOps Galaxy** is a GitOps-based Kubernetes deployment project that demonstrates modern DevOps practices using **Helm** and **ArgoCD**. This project migrates from traditional CI/CD (Jenkins) to a GitOps workflow where Git is the single source of truth.

## What This Project Is About

This project shows how to:
- Use **Helm charts** to package and deploy Kubernetes applications
- Use **ArgoCD** for GitOps-based continuous delivery
- Automate image updates with **ArgoCD Image Updater**
- Manage multiple environments (dev/staging/prod) with Helm values
- Integrate CI/CD pipelines with GitOps workflows

## Key Differences from Previous Project

| Previous Project (Cluster Chronicles) | This Project (GitOps Galaxy) |
|--------------------------------------|------------------------------|
| Jenkins for CI/CD | ArgoCD for GitOps |
| Direct `kubectl apply` | Helm charts + ArgoCD sync |
| Manual deployments | Automated GitOps sync |
| Single environment | Multi-environment (dev/staging/prod) |
| Static manifests | Templated Helm charts |

## Project Structure

```
gitops-galaxy/
├── helm-charts/
│   ├── app-chart/              # Custom Helm chart for backend/frontend
│   │   ├── Chart.yaml
│   │   ├── values.yaml
│   │   ├── values-dev.yaml
│   │   ├── values-staging.yaml
│   │   ├── values-prod.yaml
│   │   └── templates/
│   │       ├── deployment.yaml
│   │       ├── service.yaml
│   │       ├── configmap.yaml
│   │       └── ingress.yaml
│   └── README.md
├── argocd/
│   ├── applications/           # ArgoCD Application CRDs
│   │   ├── app-production.yaml
│   │   ├── app-staging.yaml
│   │   └── app-development.yaml
│   ├── config/                 # ArgoCD configuration
│   │   └── argocd-config.yaml
│   └── rbac/                   # ArgoCD RBAC
│       └── argocd-rbac.yaml
├── database/
│   ├── job-test-connection.yaml  # Database test job
│   └── README.md
├── ci-cd/
│   └── .github/workflows/      # GitHub Actions (or Jenkinsfile)
│       └── deploy.yml
├── backend/                    # Application code (migrated)
│   ├── app.py
│   ├── Dockerfile
│   └── requirements.txt
├── frontend/                   # Application code (migrated)
│   ├── app.py
│   ├── Dockerfile
│   └── requirements.txt
├── docs/                       # Documentation
│   ├── SETUP.md
│   ├── HELM_GUIDE.md
│   └── ARGOCD_GUIDE.md
└── README.md
```

## Core Concepts

### Helm
- **Charts**: Packages of Kubernetes manifests
- **Templates**: Go templated YAML files
- **Values**: Configuration files (values.yaml, values-dev.yaml, etc.)
- **Releases**: Installed instances of charts

### ArgoCD
- **GitOps**: Git as single source of truth
- **Applications**: ArgoCD Application CRD manages deployments
- **Sync**: ArgoCD syncs Git state to cluster
- **Reconciliation**: Automatic drift detection and correction

### ArgoCD Image Updater
- **Automated updates**: Monitors container registries
- **Git write-back**: Updates Git repository with new image versions
- **Semantic versioning**: Tracks patch/minor/major versions

## What Was Migrated

### ✅ Migrated (Needed)
- Backend application code (`backend/`)
- Frontend application code (`frontend/`)
- Basic Kubernetes concepts (namespaces, RBAC)
- Application manifests (converted to Helm templates)

### ❌ Not Migrated (Not Needed)
- Jenkins (replaced by ArgoCD)
- Prometheus/Grafana (not in requirements)
- EFK stack (not in requirements)
- Monitoring alerts (not in requirements)
- Testing pods (except database test job)

## Next Steps

1. **Phase 1**: Create Helm chart from existing manifests
2. **Phase 2**: Deploy database using pre-existing Helm chart
3. **Phase 3**: Install and configure ArgoCD
4. **Phase 4**: Set up ArgoCD Image Updater
5. **Phase 5**: Integrate CI/CD with ArgoCD
6. **Phase 6**: Multi-environment setup

