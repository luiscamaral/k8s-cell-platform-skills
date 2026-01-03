#!/bin/bash
# L1 LoadBalancer Integration Test
# Validates MetalLB and external-dns are working correctly

set -euo pipefail

echo "=========================================="
echo "L1 Cluster Services Validation"
echo "=========================================="

echo ""
echo "## MetalLB Status"
echo ""
kubectl get pods -n metallb-system 2>/dev/null || echo "MetalLB not deployed"

echo ""
echo "## IP Address Pools"
echo ""
kubectl get ipaddresspools -n metallb-system 2>/dev/null || echo "No IP pools configured"

echo ""
echo "## LoadBalancer Services"
echo ""
kubectl get svc -A -o wide 2>/dev/null | grep LoadBalancer || echo "No LoadBalancer services"

echo ""
echo "## External-DNS Status"
echo ""
kubectl get pods -n external-dns 2>/dev/null || echo "External-DNS not deployed"

echo ""
echo "## External-DNS Logs (last 10 lines)"
echo ""
kubectl logs -n external-dns -l app.kubernetes.io/name=external-dns --tail=10 2>/dev/null || echo "Cannot get logs"

echo ""
echo "## Karpenter Status"
echo ""
kubectl get pods -n karpenter 2>/dev/null || echo "Karpenter not deployed"

echo ""
echo "## NodePools"
echo ""
kubectl get nodepools 2>/dev/null || echo "No NodePools configured"

echo ""
echo "## NodeClaims"
echo ""
kubectl get nodeclaims 2>/dev/null || echo "No NodeClaims"

echo ""
echo "## Test Service Status"
echo ""
kubectl get svc -n default whoami 2>/dev/null || echo "Test service not deployed"

# Quick connectivity test if test service exists
TEST_IP=$(kubectl get svc whoami -n default -o jsonpath='{.status.loadBalancer.ingress[0].ip}' 2>/dev/null || echo "")
if [ -n "$TEST_IP" ]; then
    echo ""
    echo "## Connectivity Test"
    echo ""
    if curl -s --connect-timeout 5 "http://$TEST_IP" > /dev/null; then
        echo "✅ Test service reachable at $TEST_IP"
    else
        echo "❌ Cannot reach test service at $TEST_IP"
    fi
fi

echo ""
echo "=========================================="
echo "Validation complete"
echo "=========================================="
