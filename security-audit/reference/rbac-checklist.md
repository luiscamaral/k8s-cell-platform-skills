# RBAC Security Checklist

Security checklist for Kubernetes RBAC in the Cell Platform.

## Audit Commands

### List All ClusterRoleBindings

```bash
kubectl get clusterrolebindings -o wide
```

### Find cluster-admin Users

```bash
kubectl get clusterrolebindings -o json | \
  jq -r '.items[] | select(.roleRef.name=="cluster-admin") |
  .metadata.name + ": " + (.subjects[]?.name // "unknown")'
```

### Check ServiceAccount Permissions

```bash
kubectl auth can-i --list --as=system:serviceaccount:<namespace>:<sa-name>
```

### Find Overly Permissive Roles

```bash
# Roles with wildcard permissions
kubectl get clusterroles -o json | \
  jq -r '.items[] | select(.rules[]?.resources[]? == "*") | .metadata.name'
```

## Security Checklist

### 1. Principle of Least Privilege

- [ ] No unnecessary cluster-admin bindings
- [ ] ServiceAccounts have minimal permissions
- [ ] Namespace-scoped roles preferred over cluster roles
- [ ] No wildcard (*) permissions unless required

### 2. ServiceAccount Hygiene

- [ ] Default ServiceAccount not used for workloads
- [ ] ServiceAccounts created per application
- [ ] automountServiceAccountToken: false when not needed
- [ ] Token expiration configured

### 3. User/Group Bindings

- [ ] No direct user bindings (use groups)
- [ ] Groups mapped to organizational roles
- [ ] Regular access reviews

### 4. System Namespaces

- [ ] kube-system access restricted
- [ ] kube-public contains only public info
- [ ] kube-node-lease not accessible to users

## Platform-Specific Checks

### L0 (Infrastructure)

```bash
# Check Cilium permissions
kubectl get clusterrolebinding | grep cilium

# Check Talos-related ServiceAccounts
kubectl get sa -n kube-system
```

### L1 (Cluster Services)

```bash
# MetalLB permissions
kubectl get clusterrolebinding | grep metallb

# External-DNS permissions
kubectl get rolebinding -n external-dns

# Karpenter permissions
kubectl get clusterrolebinding | grep karpenter
```

### L2 (Core Platform)

```bash
# Argo CD permissions
kubectl get clusterrolebinding | grep argocd

# Kyverno permissions
kubectl get clusterrolebinding | grep kyverno
```

## Common Issues

| Issue | Risk | Remediation |
|-------|------|-------------|
| cluster-admin to ServiceAccount | Critical | Use specific permissions |
| Secrets access in roles | High | Limit to specific secrets |
| Pod exec permissions | Medium | Restrict by namespace |
| Node access | High | Limit to operators |

## Remediation Templates

### Minimal Pod Reader Role

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: pod-reader
  namespace: my-namespace
rules:
  - apiGroups: [""]
    resources: ["pods"]
    verbs: ["get", "list", "watch"]
```

### Deployment Manager Role

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: deployment-manager
  namespace: my-namespace
rules:
  - apiGroups: ["apps"]
    resources: ["deployments"]
    verbs: ["get", "list", "watch", "create", "update", "patch"]
  - apiGroups: [""]
    resources: ["pods"]
    verbs: ["get", "list", "watch"]
```

## Audit Schedule

| Check | Frequency |
|-------|-----------|
| cluster-admin bindings | Weekly |
| ServiceAccount permissions | Monthly |
| Unused roles/bindings | Monthly |
| Full RBAC audit | Quarterly |
