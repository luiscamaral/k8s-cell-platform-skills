# Kyverno Policy Patterns

Policy patterns for the Kubernetes Cell Platform.

## Policy Types

| Type | Purpose |
|------|---------|
| Validate | Block non-compliant resources |
| Mutate | Modify resources on creation |
| Generate | Create resources automatically |
| VerifyImages | Verify container image signatures |

## Directory Structure

```
l2_core-platform/configs/kyverno/
├── policies/
│   ├── require-labels.yaml
│   ├── require-limits.yaml
│   ├── restrict-registries.yaml
│   └── disallow-privileged.yaml
└── exceptions/
    └── system-exceptions.yaml
```

## Common Policies

### Require Labels

```yaml
apiVersion: kyverno.io/v1
kind: ClusterPolicy
metadata:
  name: require-labels
spec:
  validationFailureAction: Enforce
  rules:
    - name: require-app-label
      match:
        any:
          - resources:
              kinds:
                - Pod
      validate:
        message: "Label 'app' is required"
        pattern:
          metadata:
            labels:
              app: "?*"
```

### Require Resource Limits

```yaml
apiVersion: kyverno.io/v1
kind: ClusterPolicy
metadata:
  name: require-limits
spec:
  validationFailureAction: Enforce
  rules:
    - name: require-cpu-memory-limits
      match:
        any:
          - resources:
              kinds:
                - Pod
      validate:
        message: "CPU and memory limits are required"
        pattern:
          spec:
            containers:
              - resources:
                  limits:
                    memory: "?*"
                    cpu: "?*"
```

### Restrict Image Registries

```yaml
apiVersion: kyverno.io/v1
kind: ClusterPolicy
metadata:
  name: restrict-registries
spec:
  validationFailureAction: Enforce
  rules:
    - name: allowed-registries
      match:
        any:
          - resources:
              kinds:
                - Pod
      validate:
        message: "Images must be from allowed registries"
        pattern:
          spec:
            containers:
              - image: "ghcr.io/* | docker.io/library/* | quay.io/*"
```

### Disallow Privileged

```yaml
apiVersion: kyverno.io/v1
kind: ClusterPolicy
metadata:
  name: disallow-privileged
spec:
  validationFailureAction: Enforce
  rules:
    - name: no-privileged
      match:
        any:
          - resources:
              kinds:
                - Pod
      validate:
        message: "Privileged containers are not allowed"
        pattern:
          spec:
            containers:
              - securityContext:
                  privileged: "!true"
```

## Mutation Example

### Add Default Labels

```yaml
apiVersion: kyverno.io/v1
kind: ClusterPolicy
metadata:
  name: add-labels
spec:
  rules:
    - name: add-team-label
      match:
        any:
          - resources:
              kinds:
                - Pod
      mutate:
        patchStrategicMerge:
          metadata:
            labels:
              managed-by: kyverno
```

## Policy Exceptions

```yaml
apiVersion: kyverno.io/v2beta1
kind: PolicyException
metadata:
  name: system-exception
  namespace: kyverno
spec:
  exceptions:
    - policyName: require-limits
      ruleNames:
        - require-cpu-memory-limits
  match:
    any:
      - resources:
          namespaces:
            - kube-system
            - kyverno
```

## Monitoring

```bash
# View policies
kubectl get clusterpolicies

# View policy reports
kubectl get policyreports -A

# View violations
kubectl get policyreports -A -o json | jq '.items[].results[] | select(.result=="fail")'
```

## Validation Actions

| Action | Behavior |
|--------|----------|
| Enforce | Block non-compliant resources |
| Audit | Allow but report violations |
