# Database Deployment

This directory contains configuration files for deploying PostgreSQL database using Helm charts.

## Overview

We use the **Bitnami PostgreSQL Helm chart** to deploy a PostgreSQL database with persistent storage. This provides a production-ready database setup with:

- Persistent storage for data retention
- Configurable resource limits
- Security best practices
- Easy deployment and management

## Prerequisites

- Kubernetes cluster running
- Helm 3.x installed
- kubectl configured to access your cluster

## Deployment Steps

### 1. Add Bitnami Helm Repository

```bash
helm repo add bitnami https://charts.bitnami.com/bitnami
helm repo update
```

### 2. Create Database Namespace

```bash
kubectl create namespace database
```

### 3. Deploy PostgreSQL

```bash
helm install postgresql bitnami/postgresql \
  -f values-postgresql.yaml \
  -n database \
  --create-namespace
```

### 4. Verify Deployment

```bash
# Check PostgreSQL pod status
kubectl get pods -n database

# Check PostgreSQL service
kubectl get svc -n database

# Check persistent volume claim
kubectl get pvc -n database
```

### 5. Test Database Connection

```bash
# Apply the test job
kubectl apply -f job-test-connection.yaml -n database

# Watch the job logs
kubectl logs -f job/postgresql-test-connection -n database

# Check job status
kubectl get job -n database
```

### 6. Verify Data Persistence

To verify that data persists across pod restarts:

```bash
# 1. Connect to database and insert test data
kubectl run postgresql-client --rm -it --restart=Never \
  --image=postgres:15-alpine \
  --env="PGPASSWORD=$(kubectl get secret postgresql -n database -o jsonpath='{.data.password}' | base64 -d)" \
  -- psql -h postgresql.database.svc.cluster.local -U appuser -d appdb

# In the psql prompt:
CREATE TABLE persistence_test (id SERIAL PRIMARY KEY, data TEXT);
INSERT INTO persistence_test (data) VALUES ('This data should persist');
SELECT * FROM persistence_test;
\q

# 2. Delete the PostgreSQL pod
kubectl delete pod -l app.kubernetes.io/name=postgresql -n database

# 3. Wait for pod to restart (check status)
kubectl get pods -n database -w

# 4. Connect again and verify data still exists
kubectl run postgresql-client --rm -it --restart=Never \
  --image=postgres:15-alpine \
  --env="PGPASSWORD=$(kubectl get secret postgresql -n database -o jsonpath='{.data.password}' | base64 -d)" \
  -- psql -h postgresql.database.svc.cluster.local -U appuser -d appdb

# In the psql prompt:
SELECT * FROM persistence_test;
\q
```

## Configuration

### values-postgresql.yaml

This file contains all configuration for the PostgreSQL deployment:

- **Authentication**: Database credentials (change in production!)
- **Storage**: Persistent volume configuration (8Gi by default)
- **Resources**: CPU and memory limits
- **Security**: Security contexts and network policies

### Important Security Notes

⚠️ **WARNING**: The default values file contains plain-text passwords. For production:

1. Use Kubernetes Secrets (already created by Helm chart)
2. Integrate with external secret management (HashiCorp Vault, AWS Secrets Manager, etc.)
3. Never commit secrets to Git
4. Use sealed-secrets or external-secrets operator

## Accessing the Database

### From within the cluster:

```bash
# Service name: postgresql
# Port: 5432
# Connection string: postgresql.database.svc.cluster.local:5432
```

### From outside the cluster (port-forward):

```bash
kubectl port-forward svc/postgresql 5432:5432 -n database
```

Then connect using:
```bash
psql -h localhost -p 5432 -U appuser -d appdb
```

### Get Database Credentials

```bash
# Get username
kubectl get secret postgresql -n database -o jsonpath='{.data.user}' | base64 -d && echo

# Get password
kubectl get secret postgresql -n database -o jsonpath='{.data.password}' | base64 -d && echo

# Get database name
kubectl get secret postgresql -n database -o jsonpath='{.data.database}' | base64 -d && echo
```

## Upgrading

```bash
helm upgrade postgresql bitnami/postgresql \
  -f values-postgresql.yaml \
  -n database
```

## Uninstalling

```bash
# Delete the Helm release
helm uninstall postgresql -n database

# Delete the namespace (this will delete all resources)
kubectl delete namespace database
```

⚠️ **WARNING**: Deleting the namespace will delete all data unless you have backups!

## Troubleshooting

### Pod not starting

```bash
# Check pod logs
kubectl logs -l app.kubernetes.io/name=postgresql -n database

# Check pod events
kubectl describe pod -l app.kubernetes.io/name=postgresql -n database
```

### Persistent volume issues

```bash
# Check PVC status
kubectl get pvc -n database

# Check PV status
kubectl get pv

# Describe PVC for details
kubectl describe pvc data-postgresql-0 -n database
```

### Connection issues

```bash
# Verify service exists
kubectl get svc postgresql -n database

# Check service endpoints
kubectl get endpoints postgresql -n database

# Test connectivity from a pod
kubectl run test-connection --rm -it --restart=Never \
  --image=postgres:15-alpine \
  --env="PGPASSWORD=$(kubectl get secret postgresql -n database -o jsonpath='{.data.password}' | base64 -d)" \
  -- psql -h postgresql.database.svc.cluster.local -U appuser -d appdb -c "SELECT 1;"
```

## Integration with Application

To connect your backend application to this database, add environment variables:

```yaml
env:
  - name: DATABASE_HOST
    value: "postgresql.database.svc.cluster.local"
  - name: DATABASE_PORT
    value: "5432"
  - name: DATABASE_NAME
    valueFrom:
      secretKeyRef:
        name: postgresql
        key: database
  - name: DATABASE_USER
    valueFrom:
      secretKeyRef:
        name: postgresql
        key: user
  - name: DATABASE_PASSWORD
    valueFrom:
      secretKeyRef:
        name: postgresql
        key: password
```

## References

- [Bitnami PostgreSQL Chart](https://github.com/bitnami/charts/tree/main/bitnami/postgresql)
- [PostgreSQL Documentation](https://www.postgresql.org/docs/)
- [Kubernetes Persistent Volumes](https://kubernetes.io/docs/concepts/storage/persistent-volumes/)

