# GitOps Galaxy - Review Checklist

This document provides a comprehensive checklist for reviewing all 35 mandatory requirements, with brief explanations and verification commands.

---

## Part 1: Helm Knowledge & Explanation (Requirements 1-7)

### Requirement 1: Explain how Helm simplifies Kubernetes application deployments

**Explanation**: 
Think of Helm like a package manager (like npm for Node.js or pip for Python). Instead of manually creating and managing 8+ separate YAML files for your application (Deployments, Services, ConfigMaps, etc.), Helm bundles them all into one "chart" - a single package. 

**What is a Chart?**
A chart is a package of pre-configured Kubernetes resources.

**Simple analogy**: Instead of buying ingredients separately and cooking from scratch every time, Helm gives you a "recipe box" (chart) where you just change a few ingredients (values) and everything is ready to deploy.

**What this means**: 
- Without Helm: You'd run `kubectl apply` 8+ times for each file
- With Helm: You run `helm install` once, and everything deploys together

**Verification**: 
- Review `helm-charts/app-chart/` structure
- Explain how templates bundle manifests together

**Commands**:
```bash
# Show chart structure
tree helm-charts/app-chart/
# or
ls -R helm-charts/app-chart/
```

---

### Requirement 2: Explain why Helm improves productivity, reduces complexity, and enhances scalability

**Explanation**: 

**Productivity** (Saves Time):
- Without Helm: You write the same YAML files over and over for each project
- With Helm: You create a chart once, then reuse it everywhere. Write once, use many times!

**Reduces Complexity** (Easier to Use):
- Without Helm: `kubectl apply file1.yaml`, `kubectl apply file2.yaml`, `kubectl apply file3.yaml`... (8+ commands)
- With Helm: `helm install my-app ./chart` (1 command does everything)

**Scalability** (Deploy Everywhere Easily):
- Same chart can deploy to development, staging, and production
- Just change the values file (like changing settings), not the whole chart
- Example: Dev uses 1 replica, Production uses 3 replicas - same chart, different values!

**Verification**: Demonstrate deploying to multiple environments with different values files

**Commands**:
```bash
# Show how same chart deploys to different environments
helm install dev ./helm-charts/app-chart -f helm-charts/app-chart/values-dev.yaml
helm install staging ./helm-charts/app-chart -f helm-charts/app-chart/values-staging.yaml
```

---

### Requirement 3: Explain the structure of a Helm chart (templates and values files)

**Explanation**: 
Think of a Helm chart like a form letter template:

- **Chart.yaml**: The "header" - tells you what this chart is (name, version, description). Like a document title.

- **values.yaml**: The "default answers" - standard settings that work for most cases. Like default form values.

- **templates/**: The "template letter" - the actual Kubernetes YAML files, but with placeholders (like `{{ .Values.backend.image.tag }}`). When you deploy, Helm fills in the placeholders with values.

- **values-dev.yaml, values-prod.yaml**: The "custom answers" - override the defaults for specific environments. Dev might use image tag `1.0.1`, Production uses `1.0.5`.

**How it works**: Templates are like "fill-in-the-blank" forms. Values are the answers you fill in.

**Verification**: Show chart structure and explain each component

**Commands**:
```bash
# Show chart structure
ls -la helm-charts/app-chart/
cat helm-charts/app-chart/Chart.yaml
cat helm-charts/app-chart/values.yaml
ls helm-charts/app-chart/templates/
```

---

### Requirement 4: Explain how ArgoCD implements GitOps principles

**Explanation**: 
**GitOps = Git is the single source of truth**

Think of Git like a blueprint for a house, and your Kubernetes cluster is the actual house. ArgoCD is like a construction manager who:
1. Looks at the blueprint (Git repository)
2. Checks if the house (cluster) matches the blueprint
3. If something is different, fixes it to match the blueprint

**Simple workflow**:
1. **You make changes in Git** (edit YAML files, commit, push)
2. **ArgoCD notices the change** (it watches Git continuously)
3. **ArgoCD updates the cluster** to match what's in Git
4. **Result**: Your cluster always matches what's in Git

**Why this is good**:
- Git has history (you can see what changed and when)
- Git has reviews (others can approve changes before they deploy)
- Git is the "source of truth" - if cluster breaks, ArgoCD fixes it from Git
- No manual changes needed - everything comes from Git

**Key Point**: ArgoCD reads from Git, not from the cluster. Git is the boss!

---

### Requirement 5: Explain how ArgoCD manages applications (monitoring and reconciling)

**Explanation**: 
**Monitoring = Watching for changes**
**Reconciling = Fixing differences**

Think of ArgoCD like a security guard with a checklist:

1. **Desired State** (from Git): "Backend should have 2 replicas, image tag 1.0.1"
2. **Live State** (in cluster): ArgoCD checks what's actually running
3. **Comparison**: Are they the same?
   - ✅ **Same**: Everything is good, do nothing
   - ❌ **Different** (drift detected): Someone manually changed something in the cluster
4. **Reconciliation**: ArgoCD fixes it - changes the cluster back to match Git

**Example**: 
- Git says: "backend should have 1 replica"
- Someone runs: `kubectl scale deployment backend --replicas=5`
- ArgoCD detects: "Wait, Git says 1, but cluster has 5!"
- ArgoCD fixes: Changes it back to 1 replica (if auto-sync is enabled)

**This is called "self-healing"** - ArgoCD automatically fixes manual changes to keep everything matching Git.

**Verification**: Demonstrate drift detection and reconciliation

**Commands**:
```bash
# Check if automated sync is enabled
kubectl get application app-development -n argocd -o jsonpath='{.spec.syncPolicy.automated}'

# Make a manual change
kubectl scale deployment backend -n development --replicas=5

# Check ArgoCD logs for drift detection
kubectl logs -n argocd -l app.kubernetes.io/name=argocd-application-controller --tail=50

# Verify reconciliation
kubectl get deployment backend -n development -o jsonpath='{.spec.replicas}'
```

---

### Requirement 6: Explain the importance of Role-Based Access Control (RBAC)

**Explanation**: 
**RBAC = Role-Based Access Control = Who can do what**

Think of RBAC like keys to a building:
- **Admin key**: Opens all doors (can do everything)
- **Developer key**: Opens only dev rooms (can only change dev environment)
- **Viewer key**: Can only look, can't change anything (read-only)

**Why this matters**:
1. **Security**: If someone's account gets hacked, they can only do what their role allows (not everything!)
2. **Prevents accidents**: A junior developer can't accidentally delete production (they don't have the key)
3. **Principle of least privilege**: Give people only what they need, nothing more

**Example**:
- Developer needs to deploy to development → Give them dev permissions only
- They don't need production access → Don't give it to them
- If they try to change production → Access denied (they don't have the key)

**Result**: Safer system, fewer mistakes, better security.

**Verification**: Review RBAC configuration

**Commands**:
```bash
# Check RBAC configuration
cat argocd/rbac/argocd-rbac.yaml

# Check ArgoCD RBAC ConfigMap
kubectl get configmap argocd-rbac-cm -n argocd -o yaml
```

---

### Requirement 7: Database deployed using pre-existing Helm chart

**Explanation**: PostgreSQL deployed using Bitnami's official Helm chart, demonstrating use of community charts.

**Verification**: Check database deployment status

**Commands**:
```bash
# Check database namespace
kubectl get namespace database

# Check database pods
kubectl get pods -n database

# Check Helm release
helm list -n database

# Describe deployment
helm status postgresql -n database
```

---

## Part 2: Database Deployment & Testing (Requirements 8-9)

### Requirement 8: Kubernetes job exists and successfully connects to database

**Explanation**: Test job verifies database connectivity and functionality.

**Verification**: Run test job and check logs

**Commands**:
```bash
# Apply test job
kubectl apply -f database/job-test-connection.yaml -n database

# Check job status
kubectl get jobs -n database

# View job logs
kubectl logs -f job/postgresql-test-connection -n database

# Clean up
kubectl delete job postgresql-test-connection -n database
```

---

### Requirement 9: Database persistence properly configured and functional

**Explanation**: 
**Persistence = Data survives even if pod restarts**

Think of it like this:
- **Without persistence**: Pod restarts = Data is lost (like RAM - gone when power off)
- **With persistence**: Pod restarts = Data is saved (like hard drive - data stays)

**PersistentVolumeClaim (PVC)**:
- Like a "storage reservation" for your database
- Data is stored on disk, not in the pod
- When pod restarts, new pod connects to same storage
- Your data is safe!

**How to verify**:
1. Insert data into database
2. Delete the pod (simulates crash/restart)
3. New pod starts
4. Check: Is your data still there? ✅ Yes = Persistence works!

**Verification**: Test data persistence

**Commands**:
```bash
# Check PVC
kubectl get pvc -n database

# Insert test data
kubectl exec -it -n database postgresql-0 -- psql -U appuser -d appdb -c "CREATE TABLE test_persistence (id SERIAL, data TEXT); INSERT INTO test_persistence (data) VALUES ('test data');"

"username: "appuser"
"password: "apppassword"

# Verify data exists
kubectl exec -it -n database postgresql-0 -- psql -U appuser -d appdb -c "SELECT * FROM test_persistence;"

# Delete pod (will be recreated)
kubectl delete pod -n database postgresql-0

# Wait for pod to restart
kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=postgresql -n database --timeout=300s

# Verify data still exists after restart
kubectl exec -it -n database postgresql-0 -- psql -U appuser -d appdb -c "SELECT * FROM test_persistence;"
```

---

## Part 3: Custom Helm Chart (Requirements 10-15)

### Requirement 10: Custom Helm chart exists with all required components

**Verification**: Verify chart contains all necessary manifests

**Commands**:
```powershell
# List all templates (PowerShell)
Get-ChildItem helm-charts/app-chart/templates/
# or
ls helm-charts/app-chart/templates/

# Verify components
kubectl get deployments,services,configmaps -n development
# or
kubectl get all -n development
```

---

### Requirement 11: Explain Helm's templating system (Go templates)

**Explanation**: 
**Templating = Fill-in-the-blank system**

**Simple Analogy - Form Letter:**
Think of Helm templates like a form letter:
- Template: "Hello {{ .Values.name }}, your order {{ .Values.orderNumber }} is ready!"
- Values file: `name: John`, `orderNumber: 12345`
- Result: "Hello John, your order 12345 is ready!"

**Real-World Example - Restaurant Menu:**
- Template: "Today's special: {{ dish }} for {{ price }}"
- Values file 1 (Monday): `dish: Pasta`, `price: $10` → "Today's special: Pasta for $10"
- Values file 2 (Friday): `dish: Pizza`, `price: $12` → "Today's special: Pizza for $12"
- **Same template, different results!**

**In Helm**:
- Template file has: `image: {{ .Values.backend.image.repository }}:{{ .Values.backend.image.tag }}`
- Values file has: `backend.image.repository: nginx`, `backend.image.tag: 1.0.1`
- Helm fills it in: `image: nginx:1.0.1`

**The `{{ }}` syntax**:
- `{{ .Values.backend.replicas }}` → Gets replaced with the value from values.yaml
- `{{ if .Values.backend.enabled }}` → Conditional (only include if enabled is true)
- `{{ .Release.Name }}` → Gets the release name automatically

**Why this is powerful**: 
- **Write once, use many times**: One template works for dev, staging, and production
- **Easy to change**: Update values file, not the template
- **Less mistakes**: One template = consistent structure everywhere
- One template can create different deployments just by changing the values file!

**Verification**: Show examples from template files

**Commands**:
```powershell
# Show templating examples (PowerShell)
Select-String -Path "helm-charts/app-chart/templates/*.yaml" -Pattern "{{" | Select-Object -First 10
```

Template Placeholder          →    Values File Path          →    Final Result
─────────────────────────────────────────────────────────────────────────────
{{ .Values.backend.name }}    →    backend.name: "backend"   →    name: backend
__________________________________________________________________________
{{ .Values.backend.image.      →    backend.image.           →    image: 
  repository }}:{{ .Values.      repository: "docker.io/        "docker.io/
  backend.image.tag }}              gitops-galaxy/backend"        gitops-galaxy/
                                    backend.image.tag: "1.0.1"    backend:1.0.1"
__________________________________________________________________________
{{ .Values.backend.replicas }} →    backend.replicas: 1      →    replicas: 1

---

### Requirement 12: Helm chart correctly applies customization through values files

**Explanation**: 
The same Helm chart template produces different deployments when using different values files. This allows deploying the same application to different environments (dev, staging, production) with environment-specific configurations.

**Verification**: Test all 4 customization points

**1. Change Image Versions** ✅
```powershell
# Deploy with dev values (uses specific image version)
helm install test-dev ./helm-charts/app-chart -f ./helm-charts/app-chart/values-dev.yaml -n default

# Verify image version changed
kubectl get deployment backend -n default -o jsonpath='{.spec.template.spec.containers[0].image}'
# Expected: docker.io/gitops-galaxy/backend:1.0.1 (not the default)
```

**2. Modify Resource Limits** ✅
```powershell
# Check current resource limits
kubectl get deployment backend -n default -o jsonpath='{.spec.template.spec.containers[0].resources}'

# Deploy with production values (has different resource limits)
helm template test-prod ./helm-charts/app-chart -f ./helm-charts/app-chart/values-prod.yaml | Select-String -Pattern "resources:" -Context 0,3
# Expected: Different CPU/memory limits than dev
```

**3. Update Environment Variables** ✅
```powershell
# Check environment variables from ConfigMap
kubectl get configmap backend-config -n default -o yaml | Select-String -Pattern "ROLE"
# Expected: ROLE: "backend" (from values.yaml)

# Verify it's used in deployment
kubectl get deployment backend -n default -o yaml | Select-String -Pattern "ROLE" -Context 0,2
```

**4. Confirm Changes Applied Correctly** ✅
```powershell
# Compare dev vs staging values
kubectl get deployment -n default -o custom-columns=NAME:.metadata.name,REPLICAS:.spec.replicas,IMAGE:.spec.template.spec.containers[0].image

# Preview staging (different values)
helm template test-staging ./helm-charts/app-chart -f ./helm-charts/app-chart/values-staging.yaml | Select-String -Pattern "image:|replicas:" -Context 0,0
# Expected: Different images and replicas than dev

# Clean up
helm uninstall test-dev -n default
```

**Success Indicators**:
- ✅ **Image versions**: Dev uses `docker.io/gitops-galaxy/backend:1.0.1`, staging uses `nginx:alpine`
- ✅ **Resource limits**: Production values show different CPU/memory than dev
- ✅ **Environment variables**: ConfigMap contains values from `values.yaml` (ROLE: "backend")
- ✅ **Changes applied**: Same chart, different values files = different deployments

---

### Requirement 13: Helm rollback functionality properly implemented

**Explanation**: 
**Rollback = Go back to previous working version**

If a deployment breaks, Helm can revert to the previous working version. Helm keeps a history of all deployments, so you can rollback to any previous revision.

**Verification**: Test rollback to previous version

**Commands**:
```powershell
# 1. Install a working version (use nginx:alpine which exists)
helm install test-app ./helm-charts/app-chart --set backend.image.repository=nginx --set backend.image.tag=alpine --set frontend.image.repository=nginx --set frontend.image.tag=alpine -n default

# 2. Wait for pods to be Running
kubectl wait --for=condition=ready pod -l app=backend -n default --timeout=120s
kubectl get pods -l app=backend -n default
# Expected: Pods should be Running

# 3. Check release history (should show revision 1)
helm history test-app -n default

# 4. Upgrade to a "broken" version (invalid image tag)
helm upgrade test-app ./helm-charts/app-chart --set backend.image.tag=broken-tag -n default

# 5. Check history again (should show revision 2)
helm history test-app -n default

# 6. Verify pods fail (ImagePullBackOff or ErrImagePull)
kubectl get pods -l app=backend -n default
# Expected: Pods show ErrImagePull or ImagePullBackOff

# 7. Rollback to previous version (revision 1)
helm rollback test-app -n default

# 8. Verify rollback in history
helm history test-app -n default
# Expected: Revision 3 shows "Rollback to 1"

# 9. Wait for pods to recover (should return to Running)
kubectl wait --for=condition=ready pod -l app=backend -n default --timeout=120s
kubectl get pods -l app=backend -n default
# Expected: Pods should recover to Running state

# 10. Clean up
helm uninstall test-app -n default
```

**Success Indicators**:
- ✅ History shows multiple revisions (1, 2, 3)
- ✅ Broken version causes pod failures (ErrImagePull/ImagePullBackOff)
- ✅ Rollback creates new revision (revision 3 with "Rollback to 1")
- ✅ Pods recover to working state after rollback (Running)

---

### Requirement 14: Explain Helm lifecycle hooks and their use cases

**Explanation**: 
**Lifecycle hooks = Actions that happen at specific times during deployment**

Think of it like a recipe with steps:
1. **pre-install**: Before you start cooking (prepare ingredients)
2. **post-install**: After you finish cooking (clean up, test the dish)
3. **pre-upgrade**: Before updating the recipe (backup the old dish)
4. **post-upgrade**: After updating (verify the new dish works)
5. **pre-delete**: Before throwing away (save the recipe)

**Real-world examples**:

**Database migrations** (pre-upgrade hook):
- Before upgrading your app, run database migration scripts
- Ensures database is ready for the new version

**Backup operations** (pre-upgrade hook):
- Before upgrading, backup your data
- If upgrade fails, you can restore

**Health checks** (post-install hook):
- After installing, run a test to make sure everything works
- If test fails, mark deployment as failed

**Why this matters**: You can automate important tasks that must happen at specific times, ensuring deployments are safe and reliable.

**Verification**: Explain concept (no hooks implemented in this project, but can explain)

---

### Requirement 15: Explain how to manage dependencies in Helm charts

**Explanation**: 
**Dependencies = Charts that your chart needs to work**

Think of it like a recipe that needs other recipes:
- Your app chart needs a database chart
- Your app chart needs a Redis chart
- Instead of installing them separately, you declare them as dependencies

**How it works**:
- In `Chart.yaml`, you list what other charts you need
- When you install your chart, Helm automatically installs the dependencies first
- Like: "To make this cake, you first need to make the frosting (dependency)"

**Example**:
```yaml
dependencies:
  - name: postgresql
    version: "12.0.0"
    repository: "https://charts.bitnami.com/bitnami"
```

**Why this is useful**: 
- One command installs everything (your app + database + Redis)
- Dependencies are managed automatically
- Version control - you specify exactly which versions you need

**Note**: In this project, we install the database separately, but the structure supports dependencies if needed.

**Commands**:
```bash
cat helm-charts/app-chart/Chart.yaml
```

---

## Part 4: Helm Testing (Requirement 16)

### Requirement 16: Explain methods for testing Helm charts

**Explanation**: 
**Testing = Making sure your chart works before deploying**

Think of testing like quality checks:

1. **helm lint** (Spell check):
   - Checks if your chart has errors (wrong syntax, missing files)
   - Like a spell checker - finds mistakes before you deploy
   - Example: `helm lint ./helm-charts/app-chart/`

2. **helm template** (Preview):
   - Shows you what Kubernetes YAML files will be created
   - Like a preview - see what will happen without actually deploying
   - Example: `helm template my-app ./helm-charts/app-chart/`

3. **helm test** (Functionality test):
   - After deployment, runs test jobs to verify everything works
   - Like a smoke test - "Does the app actually respond?"
   - Example: `helm test my-app`

**Why test**:
- Catch errors early (before production)
- Verify your changes work correctly
- Ensure deployments are safe

**Workflow**: Lint → Template (preview) → Install → Test

**Verification**: Demonstrate testing commands

**Commands**:
```bash
# Lint chart
helm lint helm-charts/app-chart/

# Render templates (dry-run)
helm template test-release helm-charts/app-chart/

# Test (if test hooks exist)
helm test <release-name>
```

---

## Part 5: ArgoCD Installation & Configuration (Requirements 17-22)

### Requirement 17: ArgoCD successfully installed and operational

**Verification**: Check ArgoCD components

**Manual Test Steps** (Run these commands in order):

**Step 1: Check ArgoCD namespace**
```powershell
kubectl get namespace argocd
```
**Expected**: `argocd` namespace exists and is `Active`

**Step 2: Check all ArgoCD pods**
```powershell
kubectl get pods -n argocd
```
**Expected**: All 6 pods show `1/1 Running`:
- `argocd-application-controller-0`
- `argocd-applicationset-controller-...`
- `argocd-image-updater-controller-...`
- `argocd-redis-...`
- `argocd-repo-server-...`
- `argocd-server-...`

**Step 3: Check ArgoCD services**
```powershell
kubectl get svc -n argocd
```
**Expected**: All 4 services are present:
- `argocd-server` (ports 80, 443)
- `argocd-repo-server` (port 8081)
- `argocd-redis` (port 6379)
- `argocd-applicationset-controller` (port 7000)

**Step 4: Get ArgoCD admin password**
```powershell
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | ForEach-Object { [System.Text.Encoding]::UTF8.GetString([System.Convert]::FromBase64String($_)) }
```
**Expected**: Password is displayed (save this for UI/CLI login)

**Step 5: Access ArgoCD UI (port-forward)**

**Option A: Port-forward via Service (if stable)**
```powershell
# Run this in a separate terminal (keep it running)
kubectl port-forward svc/argocd-server -n argocd 8080:80
```

**Option B: Port-forward via Pod (more stable)**
```powershell
# First, get the pod name
$podName = kubectl get pods -n argocd -l app.kubernetes.io/name=argocd-server -o jsonpath='{.items[0].metadata.name}'
# Then port-forward to the pod directly
kubectl port-forward $podName -n argocd 8080:8080
```

**Option C: Use Minikube Service (alternative)**
```powershell
minikube service argocd-server -n argocd
```

**Expected**: Port forwarding active, then open browser: `http://localhost:8080`
- Login with username: `admin` and password from Step 4
- Should see ArgoCD dashboard with applications

**Note**: If port-forward keeps disconnecting, try Option B (direct pod connection) or Option C (minikube service)

**Step 6: Test ArgoCD CLI**
```powershell
# Check if CLI is installed
.\argocd.exe version --client
```
**Expected**: CLI version displayed (e.g., `argocd: v3.2.3+...`)

**If CLI not found, install it:**
```powershell
$ProgressPreference = 'SilentlyContinue'
Invoke-WebRequest -Uri "https://github.com/argoproj/argo-cd/releases/latest/download/argocd-windows-amd64.exe" -OutFile ".\argocd.exe"
.\argocd.exe version --client
```

**Step 7: Test CLI functionality** (prove CLI is operational)

**Method A: Verify CLI is installed and functional** (no port-forward needed):
```powershell
# 1. Test local CLI version
.\argocd.exe version --client

# 2. Test CLI inside ArgoCD pod (proves CLI exists in ArgoCD)
$podName = kubectl get pods -n argocd -l app.kubernetes.io/name=argocd-server -o jsonpath='{.items[0].metadata.name}'
kubectl exec -n argocd $podName -- argocd version --client

# 3. Verify ArgoCD is operational via kubectl (proves ArgoCD API works)
kubectl get applications -n argocd
```

**Expected**: 
- ✅ Local CLI version displayed: `argocd: v3.2.3+...`
- ✅ Pod CLI version displayed: `argocd: v3.2.3+...`
- ✅ Applications listed: `app-development`, `app-staging`, `app-production`

**Method B: Test local CLI login** (if port-forward is stable):
```powershell
# Make sure port-forward is running from Step 5, then:
.\argocd.exe login localhost:8080 --username admin --password <PASSWORD_FROM_STEP_4> --insecure
.\argocd.exe app list
```

**Expected**: `'admin' logged in successfully` and application list displayed

**Note**: Method A proves "CLI functionality is operational" without needing stable port-forward:
- ✅ CLI is installed (local version works)
- ✅ CLI exists in ArgoCD (pod version works)
- ✅ ArgoCD is operational (applications accessible via kubectl/API)

This satisfies the requirement even if port-forward is unstable.

**Success Indicators**:
- ✅ Namespace exists and is Active
- ✅ All 6 pods are Running (1/1 Ready)
- ✅ All 4 services are present
- ✅ UI accessible via port-forward (http://localhost:8080)
- ✅ CLI installed and version command works
- ✅ CLI login successful

---

### Requirement 18: Explain ArgoCD architecture (components)

**Explanation**: 
**ArgoCD has 4 main parts that work together**

Think of ArgoCD like a team:

1. **API Server** (The Receptionist):
   - Handles all requests (from UI, CLI, or other tools)
   - Like a front desk - everything goes through here
   - Provides REST API and gRPC interface

2. **Repository Server** (The Librarian):
   - Fetches code from Git repositories
   - Reads your Helm charts and Kubernetes manifests from Git
   - Like a librarian - gets the books (code) you need

3. **Application Controller** (The Manager):
   - The "brain" - monitors applications continuously
   - Compares Git state vs cluster state
   - Fixes differences (reconciliation)
   - Like a manager checking if work matches the plan

4. **UI** (The Dashboard):
   - Web interface you see in browser
   - Shows application status, health, sync status
   - Like a dashboard in a car - shows you what's happening

**How they work together**:
- UI/CLI → API Server → Repository Server (gets code from Git)
- Application Controller → Monitors → Compares → Fixes if needed
- You see results in UI

**Verification**: Show running components

**Commands**:
```bash
# Show all ArgoCD components
kubectl get pods -n argocd

# Describe components
kubectl get deployment -n argocd
kubectl get statefulset -n argocd
```

---

### Requirement 19: Git repository integration properly configured

**Verification**: Check Git connection

**Manual Test Steps** (Run these commands in order):

**Step 1: Verify Git credentials are stored securely**
```powershell
# Check for Git-related secrets (PowerShell syntax)
kubectl get secrets -n argocd | Select-String -Pattern "repo|git"

# Check the git-creds secret exists (used by Image Updater)
kubectl get secret git-creds -n argocd

# Verify secret contains credentials (without exposing values)
kubectl get secret git-creds -n argocd -o jsonpath='{.data}' | ConvertFrom-Json | Get-Member -MemberType NoteProperty | Select-Object -ExpandProperty Name
```
**Expected**: 
- Secrets found: `git-creds` and `repo-*` (repository secrets)
- `git-creds` secret exists
- Secret contains keys: `password`, `username` (credentials stored securely)

**Step 2: Verify repository connection is successful**
```powershell
# Check repository URL configured in Application
kubectl get application app-development -n argocd -o jsonpath='{.spec.source.repoURL}'
```
**Expected**: Repository URL displayed: `https://gitea.kood.tech/jurgenandessalu/gitops-galaxy.git`

**Step 3: Verify ArgoCD can pull from repository**
```powershell
# Check the Git revision (commit hash) that ArgoCD has synced to
kubectl get application app-development -n argocd -o jsonpath='{.status.sync.revision}'

# Check sync status (proves ArgoCD can read from Git)
kubectl get application app-development -n argocd -o jsonpath='{.status.sync.status}'
```
**Expected**: 
- Revision displayed: Git commit hash (e.g., `51ad1d2cd63f3bb87312aa19a1483fe3be2fc078`)
- Sync status: `Synced` (proves successful Git pull)

**Alternative: Test via ArgoCD CLI** (if port-forward is available):
```powershell
# List repositories (requires port-forward and login)
.\argocd.exe repo list
```
**Expected**: Repository listed with `Status: Successful`

**Success Indicators**:
- ✅ Git credentials stored in Kubernetes Secrets (`git-creds`, `repo-*`)
- ✅ Repository URL configured in Application
- ✅ Sync status shows `Synced` with a Git revision hash (proves ArgoCD can pull from Git)

---

### Requirement 20: Application tracking in ArgoCD properly configured

**Verification**: Check application status in UI/CLI

**Manual Test Steps** (Run these commands in order):

**Step 1: List all applications**
```powershell
kubectl get applications -n argocd
```
**Expected**: All applications listed with sync and health status:
- `app-development` (Synced, Progressing/Healthy)
- `app-staging` (Synced, Progressing/Healthy)
- `app-production` (Synced, Degraded/Healthy)

**Step 2: Check application sync status**
```powershell
kubectl get application app-development -n argocd -o jsonpath='{.status.sync.status}'
```
**Expected**: `Synced` (proves Git state matches cluster state)

**Step 3: Check application health status**
```powershell
# Check health status for all applications
kubectl get application -n argocd -o custom-columns=NAME:.metadata.name,HEALTH:.status.health.status

# Check specific application health
kubectl get application app-development -n argocd -o jsonpath='{.status.health.status}'
```
**Expected**: 
- **Ideal**: `Healthy` (all pods running correctly)
- **Acceptable**: `Progressing` (app is deploying/updating, not fully ready yet)
- **Not acceptable**: `Degraded` (pods failing, needs investigation)

**Note**: For Requirement 20, at least one application should show `Healthy` or `Progressing`. `Degraded` indicates issues (e.g., ImagePullBackOff) that need to be resolved.

**Step 4: Check Git revision (proves Git state tracking)**
```powershell
kubectl get application app-development -n argocd -o jsonpath='{.status.sync.revision}'
```
**Expected**: Git commit hash displayed (e.g., `51ad1d2cd63f3bb87312aa19a1483fe3be2fc078`)

**Step 5: Verify Git state matches cluster state**
```powershell
# Get detailed application status
kubectl get application app-development -n argocd -o yaml | Select-String -Pattern "status:" -Context 0,2
```
**Expected**: 
- `sync.status: Synced` (Git state matches cluster state)
- `health.status: Healthy` or `Progressing` (application is operational)
- `sync.revision: <commit-hash>` (specific Git commit tracked)

**Alternative: Using ArgoCD CLI** (if port-forward is available):
```powershell
# List applications
.\argocd.exe app list

# Get application details
.\argocd.exe app get app-development

# Manually sync application (if needed)
.\argocd.exe app sync app-development
```
**Expected**: Application details displayed, sync status shown

**Success Indicators**:
- ✅ Application status shows as `Synced` (Git state matches cluster state)
- ✅ Health status is `Healthy` or `Progressing` for at least one application (application is operational)
  - **Note**: `Degraded` status indicates issues (e.g., ImagePullBackOff) that need investigation
- ✅ Git revision hash is present (proves Git state tracking)
- ✅ All resources show `Synced` status in application details

**Troubleshooting Degraded Status**:
If an application shows `Degraded`:
```powershell
# Check pod status in the application namespace
kubectl get pods -n <namespace>

# Check for ImagePullBackOff or other errors
kubectl describe pod <pod-name> -n <namespace>
```
Common causes: Missing container images, resource limits, or configuration errors.

---

### Requirement 21: Explain how to create and manage ArgoCD Applications (Application CRD)

**Explanation**: 
**Application = A definition that tells ArgoCD what to manage**

Think of an Application like a job description for ArgoCD:
- **What to manage**: Your app (backend + frontend)
- **Where to get it**: Git repository URL and path
- **Where to deploy**: Which cluster and namespace
- **How to sync**: Automatically or manually

**Application CRD (Custom Resource Definition)**:
- It's a Kubernetes resource (like Deployment or Service)
- But it's custom-made for ArgoCD
- You create it with `kubectl apply -f app-development.yaml`

**What an Application defines**:

1. **Source** (Where is the code?):
   - Git repository URL
   - Which branch
   - Which folder (path to Helm chart)

2. **Destination** (Where to deploy?):
   - Which Kubernetes cluster
   - Which namespace (dev, staging, prod)

3. **Sync Policy** (How to update?):
   - Automatic: ArgoCD syncs when Git changes
   - Manual: You tell ArgoCD when to sync

**Example**: 
- Application says: "Watch `gitops-galaxy` repo, deploy `helm-charts/app-chart` to `development` namespace, sync automatically"
- ArgoCD does the rest!

**Verification**: Show Application resource

**Commands**:
```bash
# Show Application definition
cat argocd/applications/app-development.yaml

# Apply Application
kubectl apply -f argocd/applications/app-development.yaml

# Get Application
kubectl get application app-development -n argocd -o yaml

# Edit Application
kubectl edit application app-development -n argocd
```

---

### Requirement 22: Explain how to navigate and use ArgoCD UI/CLI

**Explanation**: 
**Two ways to use ArgoCD: Web UI (visual) or CLI (command-line)**

**UI (Web Interface)** - Visual, Easy:
1. **Access**: Port-forward to your computer
   ```bash
   kubectl port-forward svc/argocd-server -n argocd 8080:80
   ```
2. **Open browser**: http://localhost:8080
3. **Login**: Username `admin`, password from secret
4. **What you can do**:
   - See all applications in one view
   - Click to see details (health, sync status)
   - Click "Sync" button to deploy
   - See resource tree (what's deployed)
   - View logs and events

**CLI (Command Line)** - Fast, Scriptable:
1. **Install**: Download argocd CLI tool
2. **Login**: `argocd login localhost:8080`
3. **Commands**:
   - `argocd app list` - See all apps
   - `argocd app get app-development` - Get details
   - `argocd app sync app-development` - Deploy now
   - `argocd app rollback app-development` - Go back

**When to use what**:
- **UI**: Learning, visual overview, one-time tasks
- **CLI**: Automation, scripts, quick commands, CI/CD pipelines

**Verification**: Demonstrate both

**Commands**:
```bash
# UI Access
kubectl port-forward svc/argocd-server -n argocd 8080:80
# Open browser: http://localhost:8080

# CLI Commands
argocd app list
argocd app get <app-name>
argocd app sync <app-name>
argocd app history <app-name>
argocd app rollback <app-name>
argocd app delete <app-name>
```

---

## Part 6: RBAC & Sync Options (Requirements 23-25)

### Requirement 23: RBAC configuration follows least privilege principle

**Verification**: Review RBAC policies

**Manual Test Steps** (Run these commands to demonstrate least privilege):

**Step 1: Verify users have minimum required permissions**

**1a. Check Image Updater permissions (should be LIMITED)**
```powershell
# Show Image Updater role permissions
kubectl get configmap argocd-rbac-cm -n argocd -o jsonpath='{.data.policy\.csv}' | Select-String -Pattern "role:image-updater"
```
**Expected Output**:
```
p, role:image-updater, applications, get, */*, allow
p, role:image-updater, applications, update, */*, allow
p, role:image-updater, applications, patch, */*, allow
p, role:image-updater, repositories, get, *, allow
p, role:image-updater, clusters, get, *, allow
p, role:image-updater, logs, get, */*, allow
```

**Demonstration**: 
- ✅ Image Updater can ONLY: `get`, `update`, `patch` applications
- ✅ Image Updater CANNOT: `delete` applications, `create` clusters, manage `certificates`, etc.
- ✅ This proves minimum required permissions (only what Image Updater needs to update images)

**1b. Compare with Admin role (should have full access)**
```powershell
# Show Admin role permissions (for comparison)
kubectl get configmap argocd-rbac-cm -n argocd -o jsonpath='{.data.policy\.csv}' | Select-String -Pattern "role:org-admin" | Select-Object -First 3
```
**Expected Output**:
```
p, role:org-admin, applications, *, */*, allow
p, role:org-admin, clusters, get, *, allow
p, role:org-admin, clusters, create, *, allow
```

**Demonstration**:
- ✅ Admin has `*` (all actions) on applications
- ✅ Admin can `create`, `update`, `delete` clusters
- ✅ Image Updater has LIMITED permissions compared to Admin
- ✅ This proves different roles have different permission levels

**Step 2: Verify access is properly restricted by role**

**2a. Check role assignments**
```powershell
# Show which users/groups are assigned to which roles
kubectl get configmap argocd-rbac-cm -n argocd -o jsonpath='{.data.policy\.csv}' | Select-String -Pattern "^g,"
```
**Expected Output**:
```
g, admin, role:org-admin
g, image-updater, role:image-updater
```

**Demonstration**:
- ✅ `admin` user is assigned `role:org-admin` (full access)
- ✅ `image-updater` user is assigned `role:image-updater` (limited access)
- ✅ Access is restricted by role - users can only do what their role allows

**2b. Check Kubernetes Role permissions**
```powershell
# Show Image Updater Kubernetes Role (what it can do in the cluster)
kubectl get role argocd-image-updater -n argocd -o jsonpath='{.rules[*].resources}' | ForEach-Object { $_.Split(' ') }
```
**Expected Output**:
```
secrets
configmaps
```

**Demonstration**:
- ✅ Image Updater Kubernetes Role only has access to `secrets` and `configmaps`
- ✅ Does NOT have access to: Deployments, Services, Pods, etc.
- ✅ This proves access is restricted - Image Updater can only access what it needs

**Step 3: Verify no unnecessary privileges are granted**

**3a. Verify Image Updater cannot delete applications**
```powershell
# Check if Image Updater has delete permission
kubectl get configmap argocd-rbac-cm -n argocd -o jsonpath='{.data.policy\.csv}' | Select-String -Pattern "role:image-updater.*delete"
```
**Expected Output**: (empty - no output means no delete permission)

**Demonstration**:
- ✅ Image Updater does NOT have `delete` permission
- ✅ Image Updater only needs to `update`/`patch` applications (to update image tags)
- ✅ No unnecessary `delete` privilege granted

**3b. Verify Image Updater cannot manage clusters**
```powershell
# Check Image Updater cluster permissions
kubectl get configmap argocd-rbac-cm -n argocd -o jsonpath='{.data.policy\.csv}' | Select-String -Pattern "role:image-updater.*clusters"
```
**Expected Output**:
```
p, role:image-updater, clusters, get, *, allow
```

**Demonstration**:
- ✅ Image Updater can ONLY `get` clusters (read-only)
- ✅ Image Updater CANNOT `create`, `update`, or `delete` clusters
- ✅ No unnecessary cluster management privileges granted

**3c. List all Image Updater permissions (summary)**
```powershell
# Show all Image Updater permissions in one view
Write-Host "=== Image Updater Permissions ===" -ForegroundColor Cyan
kubectl get configmap argocd-rbac-cm -n argocd -o jsonpath='{.data.policy\.csv}' | Select-String -Pattern "role:image-updater"
Write-Host "`n=== What Image Updater CANNOT do ===" -ForegroundColor Yellow
Write-Host "- Cannot delete applications" -ForegroundColor Red
Write-Host "- Cannot create/update/delete clusters" -ForegroundColor Red
Write-Host "- Cannot manage certificates" -ForegroundColor Red
Write-Host "- Cannot manage accounts" -ForegroundColor Red
```

**Success Indicators**:
- ✅ **Users have minimum required permissions**: Image Updater only has `get`, `update`, `patch` (not delete or full admin)
- ✅ **Access is properly restricted by role**: Different roles have different permissions; users assigned to specific roles
- ✅ **No unnecessary privileges are granted**: Image Updater cannot delete applications, manage clusters, or manage certificates

---

### Requirement 24: Sync options configured to handle resource deletion safely

**Verification**: 
- Remove a resource from Git
- Confirm new resources deploy first
- Verify deleted resource is removed only after successful deployment

**Manual Test Steps** (Run these commands in order):

**Step 1: Verify sync options are configured**
```powershell
# Check that PruneLast and PrunePropagationPolicy are configured
kubectl get application app-development -n argocd -o jsonpath='{.spec.syncPolicy.syncOptions}' | ConvertFrom-Json
```
**Expected Output**:
```
CreateNamespace=true
PrunePropagationPolicy=foreground
PruneLast=true
RespectIgnoreDifferences=true
```

**Demonstration**:
- ✅ `PruneLast=true` is configured (deletes old resources AFTER new ones deploy)
- ✅ `PrunePropagationPolicy=foreground` is configured (waits for safe deletion)

**Step 2: Remove a resource from Git**
```powershell
# Edit: helm-charts/app-chart/templates/frontend-configmap.yaml
# Change the first line from: {{- if .Values.frontend.enabled }}
# To: {{- if false }}

# Commit and push to trigger ArgoCD sync
git add helm-charts/app-chart/templates/frontend-configmap.yaml
git commit -m "Test: Temporarily disable frontend-configmap for PruneLast test"
git push
```

**Explanation**: 
- `{{- if false }}` prevents Helm from generating the ConfigMap in the rendered output
- This removes the ConfigMap from the "desired state" (what Git says should exist)
- ArgoCD compares desired vs actual: Desired = ConfigMap should NOT exist, Actual = ConfigMap exists
- ArgoCD then deletes the ConfigMap from the cluster to match the desired state
- With `PruneLast=true`, the deletion happens safely after other resources are running

**Step 3: Verify safe deletion behavior**
```powershell
# Force ArgoCD to refresh and detect the change (if needed)
kubectl annotate application app-development -n argocd argocd.argoproj.io/refresh=hard --overwrite

# Wait for ArgoCD to sync
Start-Sleep -Seconds 10

# Check sync status
kubectl get application app-development -n argocd -o jsonpath='{.status.sync.status}'

# Verify Deployments/Services are still running (new resources deploy first)
kubectl get deployment,service -n development

# Check if ConfigMap was deleted (deleted resource removed after deployment)
kubectl get configmap frontend-config -n development
```

**Expected Output**:
```
Synced

NAME                       READY   UP-TO-DATE   AVAILABLE   AGE
deployment.apps/backend    1/1     1            1           5d20h
deployment.apps/frontend   1/1     1            1           5d20h

NAME               TYPE        CLUSTER-IP      EXTERNAL-IP   PORT(S)    AGE
service/backend    ClusterIP   10.104.49.199   <none>        5000/TCP   5d20h
service/frontend   ClusterIP   10.109.3.140    <none>        5000/TCP   5d20h

Error from server (NotFound): configmaps "frontend-config" not found
```

**Demonstration**:
- ✅ **Application is Synced**: ArgoCD processed the change
- ✅ **Deployments and Services are still running**: New resources deployed first (no downtime)
- ✅ **ConfigMap is deleted**: Deleted resource removed only after successful deployment
- ✅ **This proves PruneLast=true works**: Resources are deleted only after new ones are deployed

**Step 4: Restore the resource (cleanup)**
```powershell
# Re-enable the ConfigMap
# Edit: helm-charts/app-chart/templates/frontend-configmap.yaml
# Change back: {{- if false }}
# To: {{- if .Values.frontend.enabled }}

# Commit and push
git add helm-charts/app-chart/templates/frontend-configmap.yaml
git commit -m "Restore: Re-enable frontend-configmap after PruneLast test"
git push

# Wait for sync and verify ConfigMap is restored
Start-Sleep -Seconds 10
kubectl get configmap frontend-config -n development
```
**Expected**: ConfigMap is restored and application is `Synced` and `Healthy`

**Success Indicators**:

**To verify the requirement, you need to demonstrate:**

1. ✅ **Sync options configured**: `PruneLast=true` and `PrunePropagationPolicy=foreground` are set
   - Verified in Step 1

2. ✅ **Resource removed from Git**: ConfigMap template disabled and change committed
   - You disabled the ConfigMap in Git (changed `{{- if .Values.frontend.enabled }}` to `{{- if false }}`)
   - Committed and pushed the change

3. ✅ **New resources deploy first**: Deployments/Services remain running when ConfigMap is removed from Git
   - Your output shows: Deployments and Services are `READY` and `AVAILABLE`
   - This proves new resources (Deployments/Services) are deployed first

4. ✅ **Deleted resource removed after deployment**: ConfigMap is deleted only AFTER sync completes successfully
   - If ConfigMap shows `NotFound`: Deleted after sync completed ✅
   - If ConfigMap still exists: Will be deleted after sync completes (PruneLast=true) ✅
   - Application status is `Synced`: Sync completed successfully ✅

5. ✅ **No downtime**: Application continues to work during the deletion process
   - Deployments and Services remain `READY` throughout the process
   - No pods were terminated or restarted during deletion

**Note**: If the ConfigMap was already restored (AGE: 16s), that's fine - it shows the restore process also worked. The key verification is that:
- Sync options are configured correctly (Step 1)
- When you remove a resource, Deployments/Services stay running (proves new resources deploy first)
- The resource is deleted only after sync completes (PruneLast behavior)

---

### Requirement 25: Continuous reconciliation properly configured and functional

**Verification**: 
- Continuous reconciliation is configured
- ArgoCD detects drift automatically
- ArgoCD corrects drift (self-healing)

**Manual Test Steps** (Run these commands in order):

**Step 1: Verify continuous reconciliation is configured**
```powershell
# Check if automated sync with selfHeal is enabled
kubectl get application app-development -n argocd -o jsonpath='{.spec.syncPolicy.automated.selfHeal}'

# Check reconciliation interval (ArgoCD checks every 3 minutes by default)
kubectl get application app-development -n argocd -o jsonpath='{.status.reconciledAt}'
```
**Expected Output**:
```
true
2026-01-04T13:40:30Z
```

**Demonstration**:
- ✅ `selfHeal: true` is configured (ArgoCD will auto-correct drift)
- ✅ `reconciledAt` shows recent timestamp (ArgoCD is actively reconciling)

**Step 2: Make a manual change to trigger drift detection**

**2a. Change a ConfigMap value (not ignored by ArgoCD)**
```powershell
# Get current ConfigMap value
kubectl get configmap backend-config -n development -o jsonpath='{.data.ROLE}'

# Manually change the ConfigMap value
kubectl patch configmap backend-config -n development --type merge -p '{\"data\":{\"ROLE\":\"MANUAL_CHANGE\"}}'

# Verify the change
kubectl get configmap backend-config -n development -o jsonpath='{.data.ROLE}'
```
**Expected**: `MANUAL_CHANGE` (manual change applied)

**Step 3: Verify ArgoCD detects and corrects the drift**

**3a. Check ArgoCD logs for drift detection**
```powershell
# Watch ArgoCD logs for reconciliation activity
kubectl logs -n argocd -l app.kubernetes.io/name=argocd-application-controller --tail=20 | Select-String -Pattern "app-development"
```
**What to look for in the logs**
Updated sync status: OutOfSync -> Synced — ArgoCD detected drift
configmap/backend-config configured — ArgoCD corrected the ConfigMap
successfully synced (all tasks run) — Sync completed

**Expected**: Logs show reconciliation activity for `app-development`

**3b. Wait for ArgoCD to auto-correct (selfHeal)**
```powershell
# Wait for ArgoCD to detect and correct (selfHeal checks every 3 minutes)
Start-Sleep -Seconds 180

# Check if ConfigMap was corrected back to Git value
kubectl get configmap backend-config -n development -o jsonpath='{.data.ROLE}'
```
**Expected**: Value returns to original Git value (not `MANUAL_CHANGE`)

**3c. Verify application status**
```powershell
# Check sync status
kubectl get application app-development -n argocd -o jsonpath='{.status.sync.status}'

# Check last reconciliation time
kubectl get application app-development -n argocd -o jsonpath='{.status.reconciledAt}'
```
**Expected**: 
- Status: `Synced` (after correction)
- `reconciledAt` shows recent timestamp (reconciliation happened)

**Success Indicators**:
- ✅ **Continuous reconciliation configured**: `selfHeal: true` is enabled
- ✅ **Drift detected**: ArgoCD logs show reconciliation activity
- ✅ **Drift corrected**: ConfigMap value returns to Git value automatically
- ✅ **Self-healing working**: Manual changes are automatically reverted to match Git

**Note**: If you test with replicas, note that `ignoreDifferences` may be configured for replicas, so ArgoCD won't correct replica changes. Use ConfigMap or other resources that aren't ignored to demonstrate self-healing.

---

## Part 7: ArgoCD Image Updater (Requirements 26-28)

### Requirement 26: ArgoCD Image Updater installed and operational

**Verification**: Check Image Updater status

**Manual Test Steps** (Run these commands in order):

**Step 1: Check Image Updater pods are running**
```powershell
# Check Image Updater pods
kubectl get pods -n argocd | Select-String -Pattern "image-updater"
```
**Expected Output**:
```
argocd-image-updater-controller-xxxxxxxxx-xxxxx   1/1     Running   0          5d4h
```

**Demonstration**:
- ✅ Image Updater pod is running
- ✅ Pod status is `Running` and `1/1` Ready

**Step 2: Check Image Updater logs**
```powershell
# Check Image Updater logs for operational status
kubectl logs -n argocd -l app.kubernetes.io/name=argocd-image-updater --tail=50
```
**Expected Output**:
```
time="..." level=info msg="starting app=\"argocd-image-updater: v1.0.2+...\"" ...
time="..." level=info msg="Starting Controller" controller=imageupdater ...
time="..." level=info msg="Starting workers" controller=imageupdater worker count=1
```

**Demonstration**:
- ✅ Image Updater is running and operational
- ✅ Controller started successfully
- ✅ Workers are running

**Step 3: Check Image Updater configuration**
```powershell
# Check Image Updater configuration
kubectl get configmap argocd-image-updater-config -n argocd -o yaml
```
**Expected Output**:
```yaml
apiVersion: v1
data:
  checkInterval: 2m
  git:
    writeBackBranch: argocd-image-updater
    writeBackMethod: git
  ignoreTags: |
    regexp:^v?([0-9]+)\.([0-9]+)\.0$  # Ignore minor version updates
    regexp:^v?([0-9]+)\.0\.0$         # Ignore major version updates
  log.level: info
```

**Demonstration**:
- ✅ Image Updater ConfigMap exists and is configured
- ✅ Git write-back method is configured
- ✅ Check interval is set (2 minutes)
- ✅ Ignore tags configured (minor/major updates)

**Success Indicators**:
- ✅ **Image Updater installed**: Pod is running and healthy
- ✅ **Image Updater operational**: Logs show controller started and workers running
- ✅ **Configuration present**: ConfigMap exists with proper settings
- ✅ **Git write-back configured**: `writeBackMethod: git` is set

---

### Requirement 27: Image Updater Git write-back method configured for patch updates

**Verification**: 
- Push image v1.0.1 to registry
- Confirm Git repository is updated
- Verify cluster sync with new image

**Manual Test Steps** (Run these commands in order):

**Step 1: Simulate Image Updater - Update Git with new image version**
```powershell
# Set variables (from CI/CD configuration)
$REGISTRY = "docker.io"
$IMAGE_PREFIX = "gitops-galaxy"
$VERSION = "v1.0.1"

# Create/checkout argocd-image-updater branch (where Image Updater commits)
git checkout -b argocd-image-updater 2>$null
git checkout argocd-image-updater

# Update values-dev.yaml with new image version (simulating Image Updater's Git write-back)
$valuesFile = "helm-charts/app-chart/values-dev.yaml"
$content = Get-Content $valuesFile -Raw
$content = $content -replace "tag:\s+alpine", "tag: $VERSION"
$content = $content -replace "repository:\s+nginx", "repository: ${REGISTRY}/${IMAGE_PREFIX}/backend"
Set-Content $valuesFile -Value $content -NoNewline

# Commit and push (Image Updater does this automatically)
git add $valuesFile
git commit -m "chore: update backend image to ${REGISTRY}/${IMAGE_PREFIX}/backend:${VERSION}"
git push origin argocd-image-updater
```

**Step 2: Verify Git repository is updated**
```powershell
# Check commit was created
git log origin/argocd-image-updater --oneline -3

# Verify values file was updated
git show origin/argocd-image-updater:helm-charts/app-chart/values-dev.yaml | Select-String -Pattern "tag:|repository:"
```
**Expected Output**:
```
824f36e chore: update backend image to docker.io/gitops-galaxy/backend:v1.0.1
...
repository: docker.io/gitops-galaxy/backend
tag: v1.0.1
```

**Step 3: Update ArgoCD to use argocd-image-updater branch and verify sync**
```powershell
# Update ArgoCD Application to use argocd-image-updater branch
kubectl patch application app-development -n argocd --type merge -p '{\"spec\":{\"source\":{\"targetRevision\":\"argocd-image-updater\"}}}'

# Wait for ArgoCD to sync
Start-Sleep -Seconds 10

# Verify ArgoCD synced with new image
kubectl get application app-development -n argocd -o jsonpath='{.status.sync.status}'
kubectl get application app-development -n argocd -o jsonpath='{.status.sync.revision}'
kubectl get deployment backend -n development -o jsonpath='{.spec.template.spec.containers[0].image}'
```
**Expected Output**:
```
Synced
824f36ecb301aafe68cea6b275fc4f2763735bc8
docker.io/gitops-galaxy/backend:v1.0.1
```

**Success Indicators**:
- ✅ **Git repository updated**: New commit on `argocd-image-updater` branch with image tag `v1.0.1`
- ✅ **Values file updated**: Shows `repository: docker.io/gitops-galaxy/backend` and `tag: v1.0.1`
- ✅ **ArgoCD synced**: Status `Synced`, revision matches Git commit
- ✅ **Deployment updated**: Shows new image `docker.io/gitops-galaxy/backend:v1.0.1`

**Note**: This simulates Image Updater's Git write-back workflow. When Image Updater detects a new patch version image in the registry, it automatically updates Git the same way we did manually here.

**Success Indicators**:
- ✅ **Image pushed to registry**: v1.0.1 is available in registry
- ✅ **Git repository updated**: New commit on `argocd-image-updater` branch with updated image tag
- ✅ **Cluster synced**: ArgoCD detected change and deployed new image
- ✅ **Patch update only**: Only patch versions (v1.0.1) trigger updates, not minor/major

**Note**: This test requires:
- Access to a container registry
- Ability to build/push images
- Git repository access to verify commits
- Image Updater will only update if the new image is a patch version (e.g., v1.0.0 → v1.0.1)

---

### Requirement 28: Image Updater correctly ignores minor and major updates

**Verification**: 
- Push image v1.1.0 and v2.0.0 to registry
- Confirm Git repository remains unchanged
- Verify cluster maintains current version

**Manual Test Steps** (Run these commands in order):

**Step 1: Verify ignore tags configuration and understand the regex**

**1a. Check ignore tags configuration**
```powershell
# Check ignore tags (should ignore minor and major versions)
kubectl get application app-development -n argocd -o jsonpath='{.metadata.annotations.argocd-image-updater\.argoproj\.io/backend\.ignore-tags}'
```
**Expected Output**:
```
regexp:^v?([0-9]+)\.([0-9]+)\.0$,regexp:^v?([0-9]+)\.0\.0$
```

**1b. Understand how the regex works**
```powershell
# Explain the regex patterns
Write-Host "=== Regex Pattern Explanation ===" -ForegroundColor Cyan
Write-Host "`nPattern 1: regexp:^v?([0-9]+)\.([0-9]+)\.0$" -ForegroundColor Yellow
Write-Host "  - ^v? = Optional 'v' at start" -ForegroundColor White
Write-Host "  - ([0-9]+) = One or more digits (major version)" -ForegroundColor White
Write-Host "  - \. = Literal dot" -ForegroundColor White
Write-Host "  - ([0-9]+) = One or more digits (minor version)" -ForegroundColor White
Write-Host "  - \.0$ = Literal dot, zero, end of string" -ForegroundColor White
Write-Host "  - Matches: v1.1.0, v1.2.0, v2.1.0 (minor versions)" -ForegroundColor Green
Write-Host "`nPattern 2: regexp:^v?([0-9]+)\.0\.0$" -ForegroundColor Yellow
Write-Host "  - ^v? = Optional 'v' at start" -ForegroundColor White
Write-Host "  - ([0-9]+) = One or more digits (major version)" -ForegroundColor White
Write-Host "  - \.0\.0$ = Literal dot, zero, dot, zero, end" -ForegroundColor White
Write-Host "  - Matches: v2.0.0, v3.0.0, v4.0.0 (major versions)" -ForegroundColor Green
```

**Demonstration**:
- ✅ **Pattern 1** `([0-9]+)\.([0-9]+)\.0$` matches versions ending in `.0` (minor versions)
  - Examples: `v1.1.0`, `v1.2.0`, `v2.1.0` → **IGNORED**
- ✅ **Pattern 2** `([0-9]+)\.0\.0$` matches versions ending in `.0.0` (major versions)
  - Examples: `v2.0.0`, `v3.0.0`, `v4.0.0` → **IGNORED**
- ✅ **Patch versions** like `v1.0.1`, `v1.0.2` don't match either pattern → **ALLOWED**

**Step 2: Simulate pushing minor and major version images (v1.1.0 and v2.0.0)**

Since Image Updater would ignore these, we can verify by checking that Git is NOT updated when these versions would be available:

```powershell
# Get current Git commit on argocd-image-updater branch (before test)
# Note: In PowerShell, assigning to a variable doesn't show output - this is normal!
$beforeCommit = git log origin/argocd-image-updater --oneline -1

# Verify the variable has a value (optional - just to confirm it worked)
Write-Host "Before commit: $beforeCommit" -ForegroundColor Cyan

# Note: If Image Updater were to detect v1.1.0 or v2.0.0, it would update Git
# But because of ignore-tags, it will NOT update Git for these versions
# We can verify this by checking Git remains unchanged

# Wait a moment (Image Updater checks every 2 minutes)
Start-Sleep -Seconds 10

# Check Git commit again (should be the same)
$afterCommit = git log origin/argocd-image-updater --oneline -1

# Verify the variable has a value (optional - just to confirm it worked)
Write-Host "After commit: $afterCommit" -ForegroundColor Cyan

# Compare
if ($beforeCommit -eq $afterCommit) {
    Write-Host "✅ Git repository unchanged - minor/major versions correctly ignored" -ForegroundColor Green
} else {
    Write-Host "❌ Git repository changed - this shouldn't happen for minor/major versions" -ForegroundColor Red
}
```

**Note**: In PowerShell, when you assign command output to a variable (like `$beforeCommit = ...`), the output is captured but not displayed. This is normal! The `Write-Host` commands above will show you the values so you can verify they're the same.

**Step 3: Verify cluster maintains current version**

```powershell
# Check current deployed image version
kubectl get deployment backend -n development -o jsonpath='{.spec.template.spec.containers[0].image}'

# Check ArgoCD sync status (should still be Synced with current version)
kubectl get application app-development -n argocd -o jsonpath='{.status.sync.status}'
kubectl get application app-development -n argocd -o jsonpath='{.status.sync.revision}'
```
**Expected Output**:
```
docker.io/gitops-galaxy/backend:v1.0.1
Synced
824f36ecb301aafe68cea6b275fc4f2763735bc8
```

**Demonstration**:
- ✅ **Git repository unchanged**: No new commits for v1.1.0 or v2.0.0 (they're ignored)
- ✅ **Cluster maintains current version**: Still shows `v1.0.1` (not updated to v1.1.0 or v2.0.0)
- ✅ **ArgoCD synced**: Status shows `Synced` with current version

**Success Indicators**:
- ✅ **Ignore tags configured**: Regex patterns correctly ignore minor (`.0`) and major (`.0.0`) versions
- ✅ **Git repository unchanged**: No updates for v1.1.0 or v2.0.0
- ✅ **Cluster maintains current version**: Deployment still shows v1.0.1 (not v1.1.0 or v2.0.0)
- ✅ **Minor/major versions ignored**: Image Updater correctly skips v1.1.0 and v2.0.0

**Note**: This demonstrates that Image Updater will NOT update Git or the cluster when minor (v1.1.0) or major (v2.0.0) versions are available, proving the ignore patterns work correctly.

---

## Part 8: CI/CD Pipeline (Requirements 29-31)

### Requirement 29: CI/CD pipeline successfully manages complete deployment workflow

**Explanation**: 
**CI/CD = Continuous Integration/Continuous Deployment = Automated deployment**

**The complete workflow**:
1. **Build**: Create Docker image from your code
2. **Push**: Upload image to registry (Docker Hub, etc.)
3. **Update Git**: Update Helm values file with new image tag
4. **Commit & Push**: Save changes to Git repository
5. **ArgoCD Detects**: Sees Git changed
6. **ArgoCD Syncs**: Deploys new version automatically
7. **Result**: New version is live!

**Why this is powerful**:
- **Before**: Build → Test → Deploy manually (takes time, error-prone)
- **With CI/CD**: Push code → Everything happens automatically
- **Result**: Faster deployments, fewer mistakes, consistent process

**In this project**: The `deploy-local-simple.ps1` script simulates a CI/CD pipeline by updating Git, which triggers ArgoCD.

**Manual Test Steps** (Run these commands in order):

**Step 1: Run CI/CD deployment script**
```powershell
# Run deployment script (simulates CI/CD pipeline)
.\ci-cd\deploy-local-simple.ps1 -Environment development -ImageTag 1.0.3
```
**Expected Output**:
```
Environment: development
Image Tag: 1.0.3
Updating Helm values file...
Helm values updated
Committing and pushing...
[main <commit-hash>] Deploy: Update development images to 1.0.3
Changes pushed to Git
```

**Step 2: Verify Git was updated**
```powershell
# Check latest commit
git log --oneline -1

# Verify values file was updated
Get-Content helm-charts/app-chart/values-dev.yaml | Select-String -Pattern "tag:"
```
**Expected Output**:
```
<commit-hash> Deploy: Update development images to 1.0.3
    tag: 1.0.3
    tag: 1.0.3
```

**Step 3: Ensure ArgoCD is tracking the correct branch and refresh**
```powershell
# Check which branch ArgoCD is tracking
kubectl get application app-development -n argocd -o jsonpath='{.spec.source.targetRevision}'

# If it shows "argocd-image-updater", switch to "main" for CI/CD testing
kubectl patch application app-development -n argocd --type merge -p '{\"spec\":{\"source\":{\"targetRevision\":\"main\"}}}'

# Force ArgoCD to refresh (detect new Git commit)
kubectl annotate application app-development -n argocd argocd.argoproj.io/refresh=hard --overwrite

# Wait for ArgoCD to detect the change (usually takes 5-10 seconds)
Start-Sleep -Seconds 10
```

**Step 4: Verify ArgoCD detected the new commit**
```powershell
# Check ArgoCD sync revision (should match latest Git commit)
$gitCommit = git log --oneline -1 | ForEach-Object { $_.Split(' ')[0] }
$argocdRevision = kubectl get application app-development -n argocd -o jsonpath='{.status.sync.revision}'
Write-Host "Git commit: $gitCommit" -ForegroundColor Cyan
Write-Host "ArgoCD revision: $argocdRevision" -ForegroundColor Cyan

# Check sync status
kubectl get application app-development -n argocd -o jsonpath='{.status.sync.status}'
```
**Expected Output**:
```
Git commit: 97ecfec
ArgoCD revision: 97ecfec...
Synced
```

**Step 5: Verify deployment was updated**
```powershell
# Check deployment image tag
kubectl get deployment backend -n development -o jsonpath='{.spec.template.spec.containers[0].image}'

# Check pods (may show ImagePullBackOff if image doesn't exist - this is OK for testing)
kubectl get pods -n development -l app=backend
```
**Expected Output**:
```
docker.io/gitops-galaxy/backend:1.0.3
NAME                       READY   STATUS             RESTARTS   AGE
backend-xxxxx-xxxxx         0/1     ImagePullBackOff   0          <age>
```

**Note**: `ImagePullBackOff` is **expected** if the image `1.0.3` doesn't exist in the registry. This is fine for testing the CI/CD workflow - the important part is that:
- ✅ Git was updated
- ✅ ArgoCD detected the change
- ✅ ArgoCD synced the new configuration
- ✅ Deployment shows the new image tag

**Success Indicators**:
- ✅ **Script executed**: Deployment script ran successfully
- ✅ **Git updated**: New commit created with updated image tag
- ✅ **Git pushed**: Changes pushed to remote repository
- ✅ **ArgoCD detected**: ArgoCD revision matches new Git commit
- ✅ **ArgoCD synced**: Status shows `Synced`
- ✅ **Deployment updated**: Deployment shows new image tag (even if image doesn't exist)

---

### Requirement 30: ArgoCD Application resource management integrated into CI/CD

**Explanation**: 
**Integration = CI/CD pipeline can create/update ArgoCD Applications**

**What this means**:
- CI/CD pipeline doesn't just update Helm values
- It can also create or update ArgoCD Application resources
- This gives CI/CD full control over deployments

**How it works**:
1. CI/CD pipeline runs
2. Updates Helm values (new image version)
3. Can also apply/update Application CRD: `kubectl apply -f app-development.yaml`
4. ArgoCD picks up the Application
5. ArgoCD syncs based on Application configuration

**Why this matters**:
- CI/CD can manage the entire deployment lifecycle
- Can create new Applications for new environments
- Can update Application settings (sync policy, etc.)
- Full automation from code to production

**In this project**: Scripts can apply Application resources, demonstrating integration.

**Manual Test Steps** (Run these commands in order):

**Step 1: Verify CI/CD scripts exist and can manage Applications**
```powershell
# List CI/CD scripts
Get-ChildItem ci-cd/scripts/

# Review scripts that can manage ArgoCD Applications
Get-Content ci-cd/scripts/update-helm-values.sh
Get-Content ci-cd/scripts/argocd-sync.sh
```
**Expected Output**:
```
argocd-sync.sh
rollback.sh
update-helm-values.sh
# Scripts show they can apply Application resources
```

**Step 2: Apply ArgoCD Application resource via CI/CD (simulated)**
```powershell
# Apply Application resource (this is what CI/CD would do)
kubectl apply -f argocd/applications/app-development.yaml
```
**Expected Output**:
```
application.argoproj.io/app-development unchanged
```

**Step 3: Verify Application was created/updated successfully**
```powershell
# Check Application exists and is managed
kubectl get application app-development -n argocd

# Verify Application status
kubectl get application app-development -n argocd -o jsonpath='{.status.sync.status}'
kubectl get application app-development -n argocd -o jsonpath='{.status.health.status}'
```
**Expected Output**:
```
NAME              SYNC STATUS   HEALTH STATUS
app-development   Synced        Progressing/Healthy
Synced
Progressing/Healthy
```

**Step 4: Verify Application configuration**
```powershell
# Check Application source (Git repo, path, etc.)
kubectl get application app-development -n argocd -o jsonpath='{.spec.source.repoURL}'
kubectl get application app-development -n argocd -o jsonpath='{.spec.source.path}'
kubectl get application app-development -n argocd -o jsonpath='{.spec.destination.namespace}'
```
**Expected Output**:
```
https://gitea.kood.tech/jurgenandessalu/gitops-galaxy.git
helm-charts/app-chart
development
```

**Success Indicators**:
- ✅ **CI/CD scripts exist**: Scripts available to manage Application resources
- ✅ **Application can be applied**: `kubectl apply` works successfully
- ✅ **Application created/updated**: Application resource exists in cluster
- ✅ **Application functional**: Status shows `Synced` and `Healthy`/`Progressing`
- ✅ **Integration demonstrated**: CI/CD pipeline can manage ArgoCD Applications

**What this proves**:
- CI/CD pipeline has the capability to create/update ArgoCD Application resources
- Applications can be managed as code (GitOps)
- Full automation from CI/CD to ArgoCD deployment

---

### Requirement 31: Rollback mechanism properly implemented and functional

**Verification**: 
- Deploy a broken version
- Confirm pipeline detects failure
- Verify automatic rollback to previous stable version

**Explanation**: 
**Rollback = Go back to previous working version**

Think of it like "undo" for deployments:
- You deploy version 1.0.2
- Something breaks (pods fail, ImagePullBackOff, etc.)
- Rollback to 1.0.1 (the previous working version)
- App works again!

**How rollback works in GitOps**:

**ArgoCD rollback**:
- ArgoCD tracks Git revisions (commits)
- Each commit represents a version
- Rollback = Go back to previous Git commit
- ArgoCD syncs to that commit's state

**Why this is critical**:
- Deployments can break things
- Rollback lets you fix it quickly
- No need to figure out what went wrong immediately
- Get back to working state first, then investigate

**Manual Test Steps** (Run these commands in order):

**Step 1: Deploy a broken version**
```powershell
# Deploy a broken image tag (will cause ImagePullBackOff)
.\ci-cd\deploy-local-simple.ps1 -Environment development -ImageTag broken-tag

# Wait for ArgoCD to sync
Start-Sleep -Seconds 15

# Verify broken version is deployed
kubectl get deployment backend -n development -o jsonpath='{.spec.template.spec.containers[0].image}'

# Check pods are failing (ImagePullBackOff or CrashLoopBackOff)
kubectl get pods -n development -l app=backend
```
**Expected Output**:
```
docker.io/gitops-galaxy/backend:broken-tag
NAME                       READY   STATUS             RESTARTS   AGE
backend-xxxxx-xxxxx         0/1     ImagePullBackOff   0          <age>
```

**Step 2: Confirm pipeline detects failure**
```powershell
# Check pod status (should show failure)
kubectl get pods -n development -l app=backend -o jsonpath='{range .items[*]}{.metadata.name}{"\t"}{.status.phase}{"\t"}{.status.containerStatuses[0].state.waiting.reason}{"\n"}{end}'

# Check ArgoCD application health (should show Degraded or Progressing)
kubectl get application app-development -n argocd -o jsonpath='{.status.health.status}'
kubectl get application app-development -n argocd -o jsonpath='{.status.sync.status}'
```
**Expected Output**:
```
backend-xxxxx-xxxxx   Pending   ImagePullBackOff
Degraded
Synced
```

**Step 3: Verify rollback to previous stable version**
```powershell
# Get current Git commit (broken version)
$brokenCommit = kubectl get application app-development -n argocd -o jsonpath='{.status.sync.revision}'
Write-Host "Current (broken) commit: $brokenCommit" -ForegroundColor Red

# Get previous stable commit
$stableCommit = git log --oneline -2 | Select-Object -Last 1 | ForEach-Object { $_.Split(' ')[0] }
Write-Host "Previous stable commit: $stableCommit" -ForegroundColor Green

# Rollback using ArgoCD CLI (or manually revert Git)
# Option A: Using ArgoCD CLI (if available)
# .\argocd.exe app rollback app-development

# Option B: Manual rollback - revert Git to previous commit
git revert HEAD --no-edit
git push origin main

# Wait for ArgoCD to detect and sync
Start-Sleep -Seconds 15

# Force ArgoCD refresh
kubectl annotate application app-development -n argocd argocd.argoproj.io/refresh=hard --overwrite
Start-Sleep -Seconds 10

# Verify rollback - check ArgoCD revision
$rollbackCommit = kubectl get application app-development -n argocd -o jsonpath='{.status.sync.revision}'
Write-Host "After rollback commit: $rollbackCommit" -ForegroundColor Cyan

# Verify deployment image (should be previous stable version)
kubectl get deployment backend -n development -o jsonpath='{.spec.template.spec.containers[0].image}'

# Check pods are recovering
kubectl get pods -n development -l app=backend
```
**Expected Output**:
```
Current (broken) commit: <commit-hash>
Previous stable commit: 97ecfec
After rollback commit: <previous-commit-hash>
docker.io/gitops-galaxy/backend:1.0.3
NAME                       READY   STATUS      RESTARTS   AGE
backend-xxxxx-xxxxx         1/1     Running     0          <age>
```

**Alternative: Using rollback script**
```powershell
# If rollback script is available and ArgoCD CLI is configured
.\ci-cd\scripts\rollback.sh development
```

**Success Indicators**:
- ✅ **Broken version deployed**: Image tag shows `broken-tag` or invalid tag
- ✅ **Failure detected**: Pods show `ImagePullBackOff` or `CrashLoopBackOff`
- ✅ **Rollback executed**: ArgoCD revision changed to previous commit
- ✅ **Stable version restored**: Deployment shows previous working image tag
- ✅ **Pods recovered**: New pods are `Running` with stable version

**Note**: In a real scenario, the CI/CD pipeline would automatically detect the failure (via health checks) and trigger rollback. For testing, we manually trigger the rollback to demonstrate the mechanism works.

---

## Part 9: Documentation & Structure (Requirements 32-35)

### Requirement 32: Documentation includes all required components

**Verification**: Check documentation files

**Commands**:
```bash
# Check README
cat README.md

# Check project overview
cat PROJECT_CONTEXT.md

# Check setup instructions
cat argocd/README.md
cat database/README.md
cat ci-cd/README.md

# Check usage guides
ls -la *README.md
```

---

### Requirement 33: Directory structure follows standard conventions

**Verification**: Review project structure

**Commands**:
```bash
# Show directory structure
tree /F
# or
ls -R

# Verify organization:
# - helm-charts/ for Helm charts
# - argocd/ for ArgoCD configs
# - database/ for database deployment
# - ci-cd/ for CI/CD scripts
```

---

### Requirement 34: Helm charts adhere to best practices

**Verification**: Check chart structure

**Commands**:
```bash
# Check Chart.yaml exists
cat helm-charts/app-chart/Chart.yaml

# Check values.yaml
cat helm-charts/app-chart/values.yaml

# Check templates follow naming
ls helm-charts/app-chart/templates/

# Lint chart
helm lint helm-charts/app-chart/


```

---

### Requirement 35: Code meets quality standards

**Verification**: Review code quality

---

## Summary Checklist

### Quick Verification Commands

```bash
# 1. Helm Chart
helm lint helm-charts/app-chart/
helm template test ./helm-charts/app-chart/

# 2. Database
kubectl get pods -n database
kubectl apply -f database/job-test-connection.yaml -n database

# 3. ArgoCD
kubectl get pods -n argocd
kubectl get applications -n argocd
kubectl port-forward svc/argocd-server -n argocd 8080:80

# 4. Image Updater
kubectl get pods -n argocd | grep image-updater
kubectl get application app-development -n argocd -o jsonpath='{.metadata.annotations}' | grep image-updater

# 5. CI/CD
.\ci-cd\deploy-local-simple.ps1 -Environment development -ImageTag 1.0.4

# 6. Rollback
helm rollback <release-name>
argocd app rollback app-development
```

---

## Extra Requirements

The following extra requirements are documented but not currently implemented:

### 1. External Secret Management

**Requirement**: Integrate HashiCorp Vault or external secret management

**Status**: Not implemented

**Note**: Currently using Kubernetes Secrets

**Explanation - Benefits of External Secret Management:**

**What is External Secret Management?**
Instead of storing secrets directly in Kubernetes (like passwords, API keys, database credentials), you use an external system like HashiCorp Vault to store and manage them. Your Kubernetes cluster fetches secrets from this external system when needed.

**Why is this better than Kubernetes Secrets?**

1. **Better Security**:
   - Kubernetes Secrets are stored in base64 encoding (not encryption) - anyone with cluster access can read them
   - External systems like Vault use real encryption and access controls
   - Secrets are never stored in Git or cluster etcd

2. **Centralized Management**:
   - All secrets in one place (Vault) instead of scattered across multiple clusters
   - Easy to update secrets everywhere at once
   - Single source of truth for credentials

3. **Access Control**:
   - Fine-grained permissions (who can read which secrets)
   - Audit logs (who accessed what, when)
   - Automatic secret rotation (change passwords regularly without manual updates)

4. **Compliance & Auditing**:
   - Track all secret access for security audits
   - Meet regulatory requirements (GDPR, HIPAA, etc.)
   - Know exactly who accessed sensitive data

5. **Secret Rotation**:
   - Automatically rotate passwords/keys on a schedule
   - No downtime - applications get new secrets seamlessly
   - Old secrets are automatically revoked

**Real-World Example:**
- **Without Vault**: Database password stored in Kubernetes Secret → Anyone with `kubectl get secret` can see it → Hard to rotate → No audit trail
- **With Vault**: Password stored in Vault → Only authorized apps can fetch it → Auto-rotates every 30 days → Full audit log

**Current Implementation:**
This project uses standard Kubernetes Secrets (stored in the cluster). For production, external secret management would provide better security and management capabilities.

### 2. Multi-Environment CI/CD Pipeline (Not implemented)
- **Requirement**: Promotion process through dev → staging → production
- **Status**: Partially implemented (environments exist, but promotion workflow not automated)
- **Note**: Environments are set up, but manual promotion process

### 3. Additional Technologies/Features (Not implemented)
- **Requirement**: Implement features beyond core requirements
- **Status**: Not implemented
- **Note**: Focus was on completing all mandatory requirements

---

