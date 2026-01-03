# Talos CLI Reference

Quick reference for common Talos operations in the Kubernetes Cell Platform.

## Connection Setup

```bash
# Set context (if not using default)
export TALOSCONFIG=~/.talos/config

# Test connection
talosctl --nodes 192.168.100.51 version
```

## Health & Status

```bash
# Cluster health
talosctl --nodes 192.168.100.51 health

# Service status
talosctl --nodes 192.168.100.51 services

# Cluster members
talosctl --nodes 192.168.100.51 get members

# etcd status
talosctl --nodes 192.168.100.51 etcd status
```

## Logs & Debugging

```bash
# Service logs
talosctl --nodes <node> logs kubelet
talosctl --nodes <node> logs containerd
talosctl --nodes <node> logs etcd

# Dmesg
talosctl --nodes <node> dmesg

# Process list
talosctl --nodes <node> processes
```

## Configuration

```bash
# View current config
talosctl --nodes <node> get machineconfig -o yaml

# Apply new config
talosctl --nodes <node> apply-config --file machineconfig.yaml

# Validate config
talosctl validate --config machineconfig.yaml --mode metal
```

## Upgrades

```bash
# Check current version
talosctl --nodes <node> version

# Upgrade Talos
talosctl --nodes <node> upgrade --image ghcr.io/siderolabs/installer:v1.11.5

# Upgrade Kubernetes
talosctl --nodes <node> upgrade-k8s --to 1.34.1
```

## Cluster Operations

```bash
# Bootstrap (first control plane only)
talosctl bootstrap --nodes 192.168.100.51

# Generate kubeconfig
talosctl kubeconfig --nodes 192.168.100.51

# Reset node (DESTRUCTIVE)
talosctl --nodes <node> reset --graceful=false
```

## Disk & Storage

```bash
# List disks
talosctl --nodes <node> disks

# List mounts
talosctl --nodes <node> mounts
```

## Network

```bash
# Network interfaces
talosctl --nodes <node> get addresses

# Routes
talosctl --nodes <node> get routes

# DNS resolvers
talosctl --nodes <node> get resolvers
```

## Multi-Node Operations

```bash
# Run on all control planes
talosctl --nodes 192.168.100.51,192.168.100.52,192.168.100.53 health

# Run on all workers
talosctl --nodes 192.168.100.61,192.168.100.62,192.168.100.63 services
```
