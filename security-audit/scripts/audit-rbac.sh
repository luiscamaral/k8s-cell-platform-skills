#!/bin/bash
# RBAC Security Audit Script
# Audits Kubernetes RBAC configuration for security issues

set -euo pipefail

echo "=========================================="
echo "RBAC Security Audit Report"
echo "Generated: $(date -Iseconds)"
echo "=========================================="

echo ""
echo "## Cluster-Admin Bindings (CRITICAL)"
echo ""
kubectl get clusterrolebindings -o json 2>/dev/null | \
  jq -r '.items[] | select(.roleRef.name=="cluster-admin") |
  "- " + .metadata.name + ": " + (.subjects[]?.kind // "unknown") + "/" + (.subjects[]?.name // "unknown")' || \
  echo "Cannot list clusterrolebindings"

echo ""
echo "## Wildcard Permission Roles (HIGH RISK)"
echo ""
kubectl get clusterroles -o json 2>/dev/null | \
  jq -r '.items[] | select(.rules[]?.resources[]? == "*" and .rules[]?.verbs[]? == "*") |
  "- " + .metadata.name' || \
  echo "Cannot check roles"

echo ""
echo "## ServiceAccounts with Secrets Access"
echo ""
kubectl get clusterroles -o json 2>/dev/null | \
  jq -r '.items[] | select(.rules[]?.resources[]? == "secrets") |
  "- " + .metadata.name + " (verbs: " + (.rules[] | select(.resources[]? == "secrets") | .verbs | join(",")) + ")"' | \
  head -20 || echo "Cannot check"

echo ""
echo "## Namespaces Without Network Policies"
echo ""
for ns in $(kubectl get ns -o jsonpath='{.items[*].metadata.name}' 2>/dev/null); do
  count=$(kubectl get networkpolicies -n "$ns" --no-headers 2>/dev/null | wc -l | tr -d ' ')
  if [ "$count" -eq "0" ]; then
    echo "- $ns"
  fi
done

echo ""
echo "## Privileged Pods"
echo ""
kubectl get pods -A -o json 2>/dev/null | \
  jq -r '.items[] | select(.spec.containers[].securityContext.privileged==true) |
  "- " + .metadata.namespace + "/" + .metadata.name' || \
  echo "Cannot check pods"

echo ""
echo "## Host Network Pods"
echo ""
kubectl get pods -A -o json 2>/dev/null | \
  jq -r '.items[] | select(.spec.hostNetwork==true) |
  "- " + .metadata.namespace + "/" + .metadata.name' || \
  echo "Cannot check pods"

echo ""
echo "## Default ServiceAccount Usage"
echo ""
kubectl get pods -A -o json 2>/dev/null | \
  jq -r '.items[] | select(.spec.serviceAccountName=="default") |
  "- " + .metadata.namespace + "/" + .metadata.name' | \
  head -10 || echo "Cannot check"

echo ""
echo "## Summary Statistics"
echo ""
echo "ClusterRoles: $(kubectl get clusterroles --no-headers 2>/dev/null | wc -l | tr -d ' ')"
echo "ClusterRoleBindings: $(kubectl get clusterrolebindings --no-headers 2>/dev/null | wc -l | tr -d ' ')"
echo "Roles: $(kubectl get roles -A --no-headers 2>/dev/null | wc -l | tr -d ' ')"
echo "RoleBindings: $(kubectl get rolebindings -A --no-headers 2>/dev/null | wc -l | tr -d ' ')"
echo "ServiceAccounts: $(kubectl get sa -A --no-headers 2>/dev/null | wc -l | tr -d ' ')"

echo ""
echo "=========================================="
echo "Audit complete"
echo "=========================================="
