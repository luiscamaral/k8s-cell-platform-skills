# MetalLB Configuration Guide

MetalLB provides LoadBalancer services for the Kubernetes Cell Platform on Proxmox.

## Current Configuration

- **Version**: 0.15.3
- **Mode**: L2 Advertisement
- **IP Pool**: 192.168.100.200-250
- **Namespace**: metallb-system

## Directory Structure

```
l1_cluster-platform/metallb/
├── kustomization.yaml
├── namespace.yaml
├── ipaddresspool.yaml
└── l2advertisement.yaml
```

## IP Address Pool

```yaml
apiVersion: metallb.io/v1beta1
kind: IPAddressPool
metadata:
  name: default-pool
  namespace: metallb-system
spec:
  addresses:
    - 192.168.100.200-192.168.100.250
```

## L2 Advertisement

```yaml
apiVersion: metallb.io/v1beta1
kind: L2Advertisement
metadata:
  name: default
  namespace: metallb-system
spec:
  ipAddressPools:
    - default-pool
```

## Usage

### Create LoadBalancer Service

```yaml
apiVersion: v1
kind: Service
metadata:
  name: my-service
spec:
  type: LoadBalancer
  ports:
    - port: 80
      targetPort: 8080
  selector:
    app: my-app
```

### Request Specific IP

```yaml
apiVersion: v1
kind: Service
metadata:
  name: my-service
  annotations:
    metallb.universe.tf/loadBalancerIPs: "192.168.100.210"
spec:
  type: LoadBalancer
  ...
```

### Share IP Between Services

```yaml
metadata:
  annotations:
    metallb.universe.tf/allow-shared-ip: "shared-group"
```

## Troubleshooting

### Check Assigned IPs

```bash
kubectl get svc -A -o wide | grep LoadBalancer
```

### Check Speaker Pods

```bash
kubectl get pods -n metallb-system
kubectl logs -n metallb-system -l app=metallb,component=speaker
```

### Check IP Pool Status

```bash
kubectl get ipaddresspools -n metallb-system -o yaml
```

### Common Issues

| Issue | Solution |
|-------|----------|
| Service stuck Pending | Check IP pool has available addresses |
| IP not reachable | Verify L2 mode, check speaker logs |
| Duplicate IP | Use allow-shared-ip annotation |
