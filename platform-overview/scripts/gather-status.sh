#!/bin/bash
# Platform Overview Status Gatherer
# Collects comprehensive status from all deployed layers

set -euo pipefail

echo "=========================================="
echo "Kubernetes Cell Platform - Status Report"
echo "Generated: $(date -Iseconds)"
echo "=========================================="

echo ""
echo "## Cluster Health"
echo ""
kubectl get nodes -o wide 2>/dev/null || echo "Cannot connect to cluster"

echo ""
echo "## Problematic Pods"
echo ""
kubectl get pods -A 2>/dev/null | grep -Ev "Running|Completed" || echo "All pods healthy"

echo ""
echo "## L0 - Infrastructure (kube-system)"
echo ""
kubectl get pods -n kube-system -l k8s-app=cilium 2>/dev/null | head -5 || echo "Cilium not found"

echo ""
echo "## L1 - Cluster Services"
echo ""
echo "### MetalLB"
kubectl get pods -n metallb-system 2>/dev/null || echo "MetalLB not deployed"

echo ""
echo "### External-DNS"
kubectl get pods -n external-dns 2>/dev/null || echo "External-DNS not deployed"

echo ""
echo "### Karpenter"
kubectl get pods -n karpenter 2>/dev/null || echo "Karpenter not deployed"

echo ""
echo "## L2 - Core Platform"
echo ""
echo "### Argo CD"
kubectl get pods -n argocd 2>/dev/null || echo "Argo CD not deployed"

echo ""
echo "### Kyverno"
kubectl get pods -n kyverno 2>/dev/null || echo "Kyverno not deployed"

echo ""
echo "### Linkerd"
kubectl get pods -n linkerd 2>/dev/null || echo "Linkerd not deployed"

echo ""
echo "## Resource Usage"
echo ""
kubectl top nodes 2>/dev/null || echo "Metrics server not available"

echo ""
echo "=========================================="
echo "Status report complete"
echo "=========================================="
