# Multi-Environment Namespaces and Resource Management

This directory contains Kubernetes namespace definitions and resource quotas for managing multiple environments (development, staging, production).

## Files

- `namespaces.yaml` - Creates namespaces for all environments
- `resource-quotas.yaml` - Defines resource quotas per environment
- `limit-ranges.yaml` - Defines default resource limits per environment

## Deployment

### Create All Namespaces and Resource Quotas

```bash
# Apply all namespace configurations
kubectl apply -f argocd/namespaces/
```

### Apply Individually

```bash
# Create namespaces
kubectl apply -f argocd/namespaces/namespaces.yaml

# Create resource quotas
kubectl apply -f argocd/namespaces/resource-quotas.yaml

# Create limit ranges
kubectl apply -f argocd/namespaces/limit-ranges.yaml
```

## Resource Allocation

### Development
- **CPU**: 2 requests / 4 limits
- **Memory**: 4Gi requests / 8Gi limits
- **Storage**: 10Gi
- **Pods**: 10 max
- **Purpose**: Development and testing

### Staging
- **CPU**: 4 requests / 8 limits
- **Memory**: 8Gi requests / 16Gi limits
- **Storage**: 20Gi
- **Pods**: 20 max
- **Purpose**: Pre-production testing

### Production
- **CPU**: 8 requests / 16 limits
- **Memory**: 16Gi requests / 32Gi limits
- **Storage**: 50Gi
- **Pods**: 30 max
- **Purpose**: Production workloads

## Verification

### Check Namespaces

```bash
kubectl get namespaces | grep -E "development|staging|production"
```

### Check Resource Quotas

```bash
# Development
kubectl get resourcequota -n development

# Staging
kubectl get resourcequota -n staging

# Production
kubectl get resourcequota -n production
```

### Check Limit Ranges

```bash
# Development
kubectl get limitrange -n development

# Staging
kubectl get limitrange -n staging

# Production
kubectl get limitrange -n production
```

### Describe Resource Quota

```bash
# See detailed quota information
kubectl describe resourcequota development-quota -n development
```

## Resource Quota Enforcement

Resource quotas ensure:
- **Fair resource allocation** across environments
- **Prevention of resource exhaustion** by any single environment
- **Cost control** by limiting resource usage
- **Quality of service** by guaranteeing minimum resources

## Limit Range Enforcement

Limit ranges provide:
- **Default resource limits** for containers that don't specify them
- **Minimum resource guarantees** for all containers
- **Maximum resource caps** to prevent runaway processes
- **Consistent resource management** across environments

## Updating Resource Quotas

To update resource quotas:

```bash
# Edit the quota
kubectl edit resourcequota development-quota -n development

# Or update the YAML file and reapply
kubectl apply -f argocd/namespaces/resource-quotas.yaml
```

## Troubleshooting

### Pod Creation Fails with "exceeded quota"

```bash
# Check current resource usage
kubectl describe resourcequota -n development

# Check what's using resources
kubectl get pods -n development --show-labels
kubectl top pods -n development
```

### Adjusting Quotas

If you need more resources:

1. Edit `resource-quotas.yaml`
2. Increase the `hard` limits
3. Reapply: `kubectl apply -f argocd/namespaces/resource-quotas.yaml`

## Best Practices

1. **Start conservative** - Set quotas lower initially, increase as needed
2. **Monitor usage** - Regularly check resource consumption
3. **Environment-specific** - Production gets more resources than dev
4. **Review regularly** - Adjust quotas based on actual usage patterns
5. **Document changes** - Keep track of quota adjustments

## Integration with ArgoCD

These namespaces are used by ArgoCD Applications:
- `app-development` → `development` namespace
- `app-staging` → `staging` namespace
- `app-production` → `production` namespace

ArgoCD will automatically create namespaces if `CreateNamespace=true` is set in sync options, but it's better to create them explicitly with proper labels and quotas.

