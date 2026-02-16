# GitOps Galaxy

A GitOps-based Kubernetes deployment project using **Helm** and **ArgoCD**.

## Project Overview

This project demonstrates modern GitOps practices:
- **Helm charts** for application packaging
- **ArgoCD** for GitOps-based continuous delivery
- **ArgoCD Image Updater** for automated image updates
- **Multi-environment** support (dev/staging/prod)

## Project Structure

```
gitops-galaxy/
├── backend/                    # Backend Flask application
├── frontend/                   # Frontend Flask application
├── helm-charts/
│   └── app-chart/             # Helm chart for applications
│       ├── Chart.yaml
│       ├── values.yaml
│       ├── values-dev.yaml
│       ├── values-staging.yaml
│       ├── values-prod.yaml
│       └── templates/
├── argocd/                    # ArgoCD configuration (to be created)
├── database/                  # Database deployment (to be created)
├── ci-cd/                     # CI/CD pipelines (to be created)
└── docs/                      # Documentation
```

## Current Status

✅ **All Mandatory Requirements Complete!**

**Completed:**
- ✅ Helm chart structure and templates
- ✅ Database deployment (PostgreSQL with persistence)
- ✅ ArgoCD installation and configuration
- ✅ ArgoCD Application management (dev/staging/prod)
- ✅ ArgoCD Image Updater with Git write-back
- ✅ CI/CD pipeline integration
- ✅ Multi-environment setup with resource quotas
- ✅ Rollback mechanism

**Project Status**: Production-ready GitOps workflow with automated deployments, image updates, and multi-environment support.

## Quick Start

### Install Helm Chart Locally

```bash
# Install the chart
helm install my-app ./helm-charts/app-chart

# Install with dev values
helm install my-app ./helm-charts/app-chart -f ./helm-charts/app-chart/values-dev.yaml

# Upgrade
helm upgrade my-app ./helm-charts/app-chart
```

## Documentation

- [DOCUMENTATION.md](DOCUMENTATION.md) - **Complete project documentation**
- [PROJECT_CONTEXT.md](PROJECT_CONTEXT.md) - Project overview and concepts
- [PROJECT_ROADMAP.md](PROJECT_ROADMAP.md) - Implementation roadmap
- [MIGRATION_ANALYSIS.md](MIGRATION_ANALYSIS.md) - What was migrated and why
- [REVIEW.md](REVIEW.md) - Complete requirements checklist with testing guide

### Component Documentation

- [argocd/README.md](argocd/README.md) - ArgoCD setup and configuration
- [database/README.md](database/README.md) - Database deployment guide
- [ci-cd/README.md](ci-cd/README.md) - CI/CD pipeline documentation

## Requirements

- Kubernetes cluster (Minikube, kind, or cloud)
- Helm 3.x
- kubectl

