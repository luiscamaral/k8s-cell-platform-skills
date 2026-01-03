# Argo CD Patterns

GitOps patterns used in the Kubernetes Cell Platform.

## App-of-Apps Pattern

The platform uses App-of-Apps for hierarchical application management.

```
Root Application (app-of-apps)
├── Project: core
│   ├── metrics-server
│   └── cert-manager
├── Project: security
│   ├── kyverno
│   └── sealed-secrets
└── Project: mesh
    ├── linkerd
    └── linkerd-viz
```

## Directory Structure

```
l2_core-platform/argocd/
├── app-of-apps.yaml          # Root application
├── projects/
│   ├── core.yaml
│   ├── security.yaml
│   └── mesh.yaml
└── applications/
    ├── core/
    │   ├── metrics-server.yaml
    │   └── cert-manager.yaml
    ├── security/
    │   └── kyverno.yaml
    └── mesh/
        └── linkerd.yaml
```

## Application Template

```yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: my-app
  namespace: argocd
  finalizers:
    - resources-finalizer.argocd.argoproj.io
spec:
  project: core
  source:
    repoURL: https://github.com/org/repo
    targetRevision: HEAD
    path: manifests/my-app
  destination:
    server: https://kubernetes.default.svc
    namespace: my-namespace
  syncPolicy:
    automated:
      prune: true
      selfHeal: true
    syncOptions:
      - CreateNamespace=true
```

## Project Template

```yaml
apiVersion: argoproj.io/v1alpha1
kind: AppProject
metadata:
  name: core
  namespace: argocd
spec:
  description: Core platform components
  sourceRepos:
    - '*'
  destinations:
    - namespace: '*'
      server: https://kubernetes.default.svc
  clusterResourceWhitelist:
    - group: '*'
      kind: '*'
```

## Sync Strategies

### Automated Sync

```yaml
syncPolicy:
  automated:
    prune: true      # Delete resources not in Git
    selfHeal: true   # Revert manual changes
```

### Manual Sync

```yaml
syncPolicy: {}  # No automated sync
```

## Common Commands

```bash
# List applications
argocd app list

# Get application status
argocd app get <app-name>

# Sync application
argocd app sync <app-name>

# Force sync with prune
argocd app sync <app-name> --prune

# View diff
argocd app diff <app-name>

# Rollback
argocd app rollback <app-name> <history-id>
```

## Helm with Argo CD

```yaml
spec:
  source:
    repoURL: https://charts.example.com
    chart: my-chart
    targetRevision: 1.2.3
    helm:
      values: |
        replicas: 3
        image:
          tag: v1.0.0
```

## Kustomize with Argo CD

```yaml
spec:
  source:
    repoURL: https://github.com/org/repo
    path: overlays/production
    kustomize:
      namePrefix: prod-
```

## Health Checks

Argo CD tracks resource health:

| Status | Meaning |
|--------|---------|
| Healthy | All resources running |
| Progressing | Deployment in progress |
| Degraded | Some resources unhealthy |
| Suspended | Application paused |
| Missing | Resources not found |
