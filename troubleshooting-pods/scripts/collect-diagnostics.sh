#!/bin/bash
# Pod Diagnostics Collector
# Usage: ./collect-diagnostics.sh <namespace> <pod-name>

set -euo pipefail

NAMESPACE="${1:-default}"
POD="${2:-}"

if [ -z "$POD" ]; then
    echo "Usage: $0 <namespace> <pod-name>"
    echo ""
    echo "Available namespaces:"
    kubectl get ns -o jsonpath='{.items[*].metadata.name}' | tr ' ' '\n'
    exit 1
fi

echo "=========================================="
echo "Pod Diagnostics Report"
echo "Namespace: $NAMESPACE"
echo "Pod: $POD"
echo "Generated: $(date -Iseconds)"
echo "=========================================="

echo ""
echo "## Pod Status"
echo ""
kubectl get pod "$POD" -n "$NAMESPACE" -o wide 2>/dev/null || echo "Pod not found"

echo ""
echo "## Pod Description"
echo ""
kubectl describe pod "$POD" -n "$NAMESPACE" 2>/dev/null || echo "Cannot describe pod"

echo ""
echo "## Container Logs"
echo ""
# Get all containers in the pod
CONTAINERS=$(kubectl get pod "$POD" -n "$NAMESPACE" -o jsonpath='{.spec.containers[*].name}' 2>/dev/null || echo "")

for container in $CONTAINERS; do
    echo "### Container: $container"
    echo ""
    echo "#### Current Logs (last 50 lines)"
    kubectl logs "$POD" -n "$NAMESPACE" -c "$container" --tail=50 2>/dev/null || echo "No current logs"

    echo ""
    echo "#### Previous Logs (if crashed)"
    kubectl logs "$POD" -n "$NAMESPACE" -c "$container" --previous --tail=20 2>/dev/null || echo "No previous logs"
    echo ""
done

# Check init containers
INIT_CONTAINERS=$(kubectl get pod "$POD" -n "$NAMESPACE" -o jsonpath='{.spec.initContainers[*].name}' 2>/dev/null || echo "")

if [ -n "$INIT_CONTAINERS" ]; then
    echo "## Init Container Logs"
    echo ""
    for container in $INIT_CONTAINERS; do
        echo "### Init Container: $container"
        kubectl logs "$POD" -n "$NAMESPACE" -c "$container" --tail=20 2>/dev/null || echo "No logs"
        echo ""
    done
fi

echo ""
echo "## Related Events"
echo ""
kubectl get events -n "$NAMESPACE" --field-selector "involvedObject.name=$POD" --sort-by='.lastTimestamp' 2>/dev/null || echo "No events"

echo ""
echo "## Resource Usage"
echo ""
kubectl top pod "$POD" -n "$NAMESPACE" 2>/dev/null || echo "Metrics not available"

echo ""
echo "## Node Info"
echo ""
NODE=$(kubectl get pod "$POD" -n "$NAMESPACE" -o jsonpath='{.spec.nodeName}' 2>/dev/null || echo "")
if [ -n "$NODE" ]; then
    echo "Node: $NODE"
    kubectl describe node "$NODE" | grep -A10 "Conditions:" 2>/dev/null || true
else
    echo "Pod not scheduled to a node"
fi

echo ""
echo "=========================================="
echo "Diagnostics complete"
echo "=========================================="
