# Common Pod Errors Reference

Quick reference for diagnosing common Kubernetes pod errors.

## Error States

### CrashLoopBackOff

**Symptoms**: Pod repeatedly starts and crashes

**Diagnosis**:
```bash
kubectl logs <pod> -n <ns> --previous
kubectl describe pod <pod> -n <ns>
```

**Common Causes**:
1. Application startup error
2. Missing configuration/secrets
3. Failing health probes
4. Incompatible image

**Solutions**:
- Check application logs
- Verify ConfigMaps/Secrets exist
- Adjust probe timing (initialDelaySeconds)
- Check image compatibility

---

### ImagePullBackOff

**Symptoms**: Cannot pull container image

**Diagnosis**:
```bash
kubectl describe pod <pod> -n <ns> | grep -A5 "Events"
```

**Common Causes**:
1. Wrong image name/tag
2. Private registry without credentials
3. Rate limiting (Docker Hub)
4. Network issues

**Solutions**:
- Verify image name and tag
- Create imagePullSecret
- Use authenticated registry
- Check network connectivity

---

### OOMKilled

**Symptoms**: Container killed for exceeding memory

**Diagnosis**:
```bash
kubectl describe pod <pod> -n <ns> | grep -i oom
kubectl top pod <pod> -n <ns>
```

**Solutions**:
- Increase memory limits
- Fix memory leak in application
- Optimize application memory usage

---

### Pending

**Symptoms**: Pod stuck in Pending state

**Diagnosis**:
```bash
kubectl describe pod <pod> -n <ns>
kubectl get events -n <ns>
```

**Common Causes**:
1. Insufficient resources
2. Node selector mismatch
3. PVC not bound
4. Taints preventing scheduling

**Solutions**:
- Check node resources/Karpenter
- Review nodeSelector/affinity
- Check PVC status
- Review tolerations

---

### CreateContainerConfigError

**Symptoms**: Container cannot be created

**Diagnosis**:
```bash
kubectl describe pod <pod> -n <ns>
```

**Common Causes**:
1. Missing ConfigMap/Secret
2. Invalid volume mount
3. Security context issues

**Solutions**:
- Create missing ConfigMap/Secret
- Verify volume paths
- Check security context permissions

---

### Init:Error / Init:CrashLoopBackOff

**Symptoms**: Init container failing

**Diagnosis**:
```bash
kubectl logs <pod> -n <ns> -c <init-container-name>
```

**Solutions**:
- Check init container logs
- Verify dependencies are available
- Check init container image

---

### Evicted

**Symptoms**: Pod was evicted from node

**Diagnosis**:
```bash
kubectl describe pod <pod> -n <ns> | grep -i evict
```

**Common Causes**:
1. Node under resource pressure
2. Ephemeral storage exceeded
3. Node maintenance

**Solutions**:
- Check node conditions
- Set resource requests
- Clean up unused resources

---

## Quick Diagnostic Commands

```bash
# All failing pods
kubectl get pods -A | grep -Ev "Running|Completed"

# Recent events
kubectl get events -A --sort-by='.lastTimestamp' | tail -20

# Resource pressure
kubectl describe nodes | grep -A5 "Conditions"

# Pod resource usage
kubectl top pods -A --sort-by=memory | head -20
```

## Layer-Specific Issues

### L0 (kube-system)
- Cilium: Network connectivity issues
- CoreDNS: DNS resolution failures
- etcd: Cluster health issues

### L1
- MetalLB: IP assignment failures
- external-dns: DNS record issues
- Karpenter: Node provisioning failures

### L2
- Argo CD: Sync failures
- Kyverno: Policy blocking deployments
- Linkerd: Sidecar injection issues
