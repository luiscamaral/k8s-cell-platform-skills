# Karpenter Scaling Guide

Karpenter provides node autoscaling for the Kubernetes Cell Platform on Proxmox.

## Current Configuration

- **Version**: 0.7.1
- **Provider**: Proxmox
- **Strategy**: Hybrid (static + dynamic)
- **Namespace**: karpenter

## Scaling Strategy

### Static Nodes
- 3 control plane nodes (never scaled)
- 2 static worker nodes (always running)

### Dynamic Nodes
- 0-10 additional workers
- Provisioned on demand
- ~55 second scale-up time

## Directory Structure

```
l1_cluster-platform/karpenter/
├── kustomization.yaml
├── namespace.yaml
├── nodepool.yaml
├── nodeclaim.yaml
└── provisioner.yaml
```

## NodePool Configuration

```yaml
apiVersion: karpenter.sh/v1beta1
kind: NodePool
metadata:
  name: default
spec:
  template:
    spec:
      requirements:
        - key: kubernetes.io/arch
          operator: In
          values: ["amd64"]
        - key: karpenter.sh/capacity-type
          operator: In
          values: ["on-demand"]
      nodeClassRef:
        name: default
  limits:
    cpu: 100
    memory: 200Gi
  disruption:
    consolidationPolicy: WhenUnderutilized
    consolidateAfter: 30s
```

## Common Operations

### Check Node Status

```bash
# View all nodes
kubectl get nodes --show-labels

# View Karpenter-managed nodes
kubectl get nodes -l karpenter.sh/nodepool

# View pending NodeClaims
kubectl get nodeclaims
```

### Force Scale Up

```bash
# Create pods that trigger scaling
kubectl run scale-test --image=nginx --replicas=10 --requests='cpu=500m,memory=512Mi'
```

### Force Scale Down

```bash
# Delete test pods
kubectl delete deployment scale-test

# Consolidation happens automatically after 30s
```

### Manual Node Drain

```bash
kubectl drain <node-name> --ignore-daemonsets --delete-emptydir-data
```

## Monitoring

```bash
# Karpenter controller logs
kubectl logs -n karpenter -l app.kubernetes.io/name=karpenter -f

# NodePool status
kubectl describe nodepool default

# Active NodeClaims
kubectl get nodeclaims -o wide
```

## Troubleshooting

| Issue | Solution |
|-------|----------|
| Nodes not scaling up | Check NodePool limits, Proxmox resources |
| Slow provisioning | Check Proxmox API latency, template availability |
| Nodes not consolidating | Verify consolidationPolicy, check pod disruption budgets |
| NodeClaim stuck | Check Karpenter logs for Proxmox errors |

## Proxmox-Specific Notes

- Uses Talos Linux template for new nodes
- Nodes created in same resource pool as static workers
- Network uses same VLAN as existing cluster
