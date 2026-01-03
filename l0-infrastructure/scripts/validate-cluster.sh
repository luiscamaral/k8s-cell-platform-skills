#!/bin/bash
# L0 Infrastructure Validation Script
# Validates Talos cluster health and Terraform state

set -euo pipefail

CONTROL_PLANE_IP="${1:-192.168.100.51}"

echo "=========================================="
echo "L0 Infrastructure Validation"
echo "Control Plane: $CONTROL_PLANE_IP"
echo "=========================================="

echo ""
echo "## Talos Health Check"
echo ""
if talosctl --nodes "$CONTROL_PLANE_IP" health 2>/dev/null; then
    echo "✅ Talos cluster is healthy"
else
    echo "❌ Talos health check failed"
fi

echo ""
echo "## Talos Version"
echo ""
talosctl --nodes "$CONTROL_PLANE_IP" version 2>/dev/null || echo "Cannot get version"

echo ""
echo "## Kubernetes Nodes"
echo ""
kubectl get nodes -o wide 2>/dev/null || echo "Cannot connect to Kubernetes"

echo ""
echo "## Cilium Status"
echo ""
kubectl get pods -n kube-system -l k8s-app=cilium -o wide 2>/dev/null || echo "Cilium pods not found"

echo ""
echo "## etcd Health"
echo ""
talosctl --nodes "$CONTROL_PLANE_IP" etcd status 2>/dev/null || echo "Cannot check etcd"

echo ""
echo "## Terraform State"
echo ""
if [ -f "l0_infrastructure/terraform/providers/proxmox/terraform.tfstate" ]; then
    echo "State file exists"
    cd l0_infrastructure/terraform/providers/proxmox
    terraform state list 2>/dev/null | head -10 || echo "Cannot list state"
else
    echo "No Terraform state file found"
fi

echo ""
echo "=========================================="
echo "Validation complete"
echo "=========================================="
