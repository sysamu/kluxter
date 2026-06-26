# Kluxter

Deploy Kubernetes clusters on Proxmox VE — from zero to `kubectl get nodes` in minutes.

Kluxter combines Terraform modules for VM provisioning with Ansible roles for K3s bootstrap, giving you a complete, reproducible K8s cluster on your Proxmox infrastructure.

## What it does

1. **Terraform** provisions VMs (managers + workers), distributes them across Proxmox nodes, creates a resource pool, and optionally registers DNS records
2. **Ansible** bootstraps K3s on those VMs — installs the control plane, joins workers, extracts your kubeconfig

## Architecture

```
┌─────────────────────────────────────────────────────────┐
│                    Proxmox VE Cluster                    │
│                                                         │
│   pve-1              pve-2              pve-3           │
│  ┌──────────┐      ┌──────────┐      ┌──────────┐      │
│  │ mgr-1    │      │ mgr-2    │      │ mgr-3    │      │
│  │ wrk-1    │      │ wrk-2    │      │ wrk-3    │      │
│  │ wrk-4    │      │ wrk-5    │      │ wrk-6    │      │
│  └──────────┘      └──────────┘      └──────────┘      │
│                                                         │
│  Pool: k8s-dev                                          │
└─────────────────────────────────────────────────────────┘
```

## Quick start

### 1. Provision VMs with Terraform

```hcl
module "k8s" {
  source = "github.com/your-org/kluxter//modules/cluster"

  cluster_name  = "k8s-dev"
  proxmox_nodes = ["pve-1", "pve-2", "pve-3"]

  manager_count = 3
  worker_count  = 3
  talla         = "S"    # S | M | L | XL

  ip_network         = "10.0.1"
  ip_offset_managers = 11    # → .11, .12, .13
  ip_offset_workers  = 20    # → .20, .21, .22
  gateway            = "10.0.1.1"
  template           = "ubuntu-2404-template"
  datastore          = "local-lvm"

  # ... credentials (see examples/basic/)
}
```

```bash
cd examples/basic
terraform init && terraform apply
```

### 2. Bootstrap K3s with Ansible

```bash
cd ansible
cp inventory/hosts.yml.example inventory/hosts.yml
# Edit hosts.yml with IPs from terraform output

ansible-playbook playbooks/cluster.yml --limit k8s_dev -e cluster_name=k8s_dev
```

### 3. Use your cluster

```bash
export KUBECONFIG=~/.kube/config:~/.kube/k8s_dev.yaml
kubectl config use-context k8s_dev
kubectl get nodes
```

## Modules

### Terraform

| Module | Description |
|--------|-------------|
| `modules/cluster` | Full cluster: managers + workers with round-robin node placement, Proxmox pool, configurable VM sizes |
| `modules/vm` | Single VM resource with cloud-init and DRS-friendly lifecycle |
| `modules/dns/powerdns` | A records in PowerDNS with collision safety checks |
| `modules/dns/cloudflare` | A records via Cloudflare API |

DNS modules are **optional and pluggable** — use one, both, or none.

### Ansible

| Role | Description |
|------|-------------|
| `update` | apt upgrade + conditional reboot |
| `k3s_server` | Install K3s control plane, extract join token |
| `k3s_agent` | Join worker to existing cluster |
| `kubeconfig` | Extract kubeconfig, rename context, save locally |

| Playbook | Description |
|----------|-------------|
| `cluster.yml` | Full bootstrap: OS update → K3s servers → join workers → verify → kubeconfig |
| `scale-workers.yml` | Add new workers after `terraform apply` |
| `destroy.yml` | Drain workers, remove nodes, uninstall K3s |

## VM sizes

| Size | CPU | RAM (MB) | Disk (GB) |
|------|-----|----------|-----------|
| S    | 2   | 2048     | 30        |
| M    | 4   | 4096     | 50        |
| L    | 8   | 8192     | 80        |
| XL   | 16  | 16384    | 120       |

Override by passing a custom `tallas` map to the cluster module.

## Node placement

Managers and workers are distributed across Proxmox nodes using round-robin. The VM module includes `lifecycle { ignore_changes = [target_node] }` so Proxmox DRS can freely migrate VMs without Terraform fighting it.

## DNS (optional)

DNS is fully decoupled — the cluster module outputs `manager_ips` and `worker_ips` maps that you can feed into any DNS module:

```hcl
# PowerDNS (with collision safety)
module "dns" {
  source  = "github.com/your-org/kluxter//modules/dns/powerdns"
  zone    = "example.com"
  records = merge(module.k8s.manager_ips, module.k8s.worker_ips)
  # ...
}

# Cloudflare
module "dns" {
  source  = "github.com/your-org/kluxter//modules/dns/cloudflare"
  zone_id = "your-zone-id"
  records = merge(module.k8s.manager_ips, module.k8s.worker_ips)
}
```

## Requirements

- Terraform >= 1.8
- Ansible >= 2.15
- Proxmox VE 8.x with API access
- A VM template with cloud-init and qemu-guest-agent
- Network connectivity to provisioned VMs (SSH)

## Examples

See [`examples/basic/`](examples/basic/) for a complete Terraform example.

## License

MIT
