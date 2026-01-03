# Kubernetes Cell Platform - Claude Code Configuration

## Platform Overview

The Kubernetes Cell Platform is a 7-layer architecture for deploying production-grade Kubernetes clusters:

| Layer | Name | Components | Status |
|-------|------|------------|--------|
| L0 | Infrastructure | Terraform, Talos, Cilium | Deployed |
| L1 | Cluster Services | MetalLB, DNS, Karpenter, Linkerd | Deployed |
| L2 | Core Platform | ArgoCD, Kyverno | Deployed |
| L3 | CI/Supply Chain | Tekton, Harbor | Planned |
| L4 | Observability | Prometheus, Grafana | Planned |
| L5 | Resilience | Velero | Planned |
| L6 | Security | Falco | Planned |
| L7 | Developer Portal | Backstage | Planned |

## Skills Available

This repository contains Claude Code skills for managing the platform:

- `l0-infrastructure/` - Terraform and Talos operations
- `l1-cluster-services/` - MetalLB, DNS, Karpenter management
- `l2-gitops-platform/` - ArgoCD and Kyverno operations
- `platform-overview/` - Cross-layer status and health
- `security-audit/` - Security posture assessment
- `skill-reviewer/` - Skill validation and review
- `troubleshooting-pods/` - Pod debugging workflows

## Key Directories

```
Parent Repository:
├── l0_infrastructure/     # Submodule: Terraform + Talos
├── l1_cluster-platform/   # Submodule: Cluster services
├── l2_core-platform/      # Submodule: GitOps platform
├── meta/                  # Cross-layer coordination (in parent)
└── .claude-skills/        # This submodule (skills + CLAUDE.md)
```

## Memory Files

Read these for current state:
- `meta/versions.yaml` - Version compatibility matrix
- `meta/memory/current-state.md` - Live infrastructure state
- `meta/memory/component-ownership.md` - Component responsibilities

## Quick Commands

```bash
# Cluster health
kubectl get nodes -o wide
kubectl get pods -A | grep -Ev "Running|Completed"

# Layer status
kubectl get pods -n metallb-system      # L1
kubectl get pods -n external-dns        # L1
kubectl get pods -n argocd              # L2
kubectl get pods -n kyverno             # L2
```

## Infrastructure Details

- **Provider**: Proxmox VE 8.x
- **OS**: Talos Linux v1.11.5
- **Kubernetes**: v1.34.0
- **CNI**: Cilium v1.18.5
- **DNS**: Pi-hole at 192.168.100.254
- **Load Balancer**: MetalLB (192.168.100.200-250)

## Conventions

- Use `kubectl` for cluster operations
- Use `talosctl` for node management
- Use `terraform` for infrastructure changes
- Layer order: L0 → L1 → L2 (dependencies)
