# Kluxter

Terraform modules for deploying Kubernetes-ready VM clusters on Proxmox VE.

Kluxter handles the infrastructure layer: VM provisioning, node placement, resource pooling, and DNS records. You bring your own K8s distribution (K3s, kubeadm, etc.) via Ansible or any config management tool.

## Modules

| Module | Description |
|--------|-------------|
| `modules/cluster` | Provisions a full cluster (managers + workers) with round-robin node placement, Proxmox pool, and configurable VM sizes |
| `modules/vm` | Single VM resource — used internally by `cluster`, also usable standalone |
| `modules/dns/powerdns` | Creates A records in PowerDNS with collision safety checks |
| `modules/dns/cloudflare` | Creates A records in Cloudflare |

DNS modules are **optional and pluggable** — use one, both, or none.

## Quick start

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

## VM sizes

| Size | CPU | RAM (MB) | Disk (GB) |
|------|-----|----------|-----------|
| S    | 2   | 2048     | 30        |
| M    | 4   | 4096     | 50        |
| L    | 8   | 8192     | 80        |
| XL   | 16  | 16384    | 120       |

Override by passing a custom `tallas` map:

```hcl
tallas = {
  S  = { cpu_cores = 2, ram = 4096, disk_size = 40 }
  XL = { cpu_cores = 32, ram = 65536, disk_size = 200 }
}
```

## Node placement

Managers and workers are distributed across Proxmox nodes using round-robin:

```
proxmox_nodes = ["pve-1", "pve-2", "pve-3"]

# 3 managers → one per node
# 6 workers  → two per node
```

The VM module includes `lifecycle { ignore_changes = [target_node] }` so Proxmox DRS can freely migrate VMs without Terraform fighting it.

## DNS (optional)

### PowerDNS

```hcl
module "dns" {
  source = "github.com/your-org/kluxter//modules/dns/powerdns"

  zone       = "example.com"
  server_url = "http://dns.example.com:8081"
  api_key    = var.powerdns_api_key

  records = merge(module.k8s.manager_ips, module.k8s.worker_ips)
}
```

Includes a **safety check**: queries the zone before creating records. If a record already exists with a different IP, `terraform plan` fails with a clear error — preventing accidental overwrites of production records. Disable with `safety_check = false`.

### Cloudflare

```hcl
module "dns" {
  source = "github.com/your-org/kluxter//modules/dns/cloudflare"

  zone_id = "your-zone-id"
  records = merge(module.k8s.manager_ips, module.k8s.worker_ips)
}
```

## What Kluxter does NOT do

- Install Kubernetes (use Ansible with K3s/kubeadm)
- Manage Helm charts or K8s workloads
- Configure networking inside K8s (MetalLB, ingress, etc.)

These are intentionally out of scope. Kluxter gives you the VMs and DNS — you bootstrap K8s however you prefer.

## Requirements

- Terraform >= 1.8
- Proxmox VE 8.x with API access
- A VM template with cloud-init and qemu-guest-agent
- [telmate/proxmox](https://registry.terraform.io/providers/Telmate/proxmox) provider >= 3.0

## Examples

See [`examples/basic/`](examples/basic/) for a complete working example.

## License

MIT
