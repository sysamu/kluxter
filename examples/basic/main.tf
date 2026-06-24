terraform {
  required_version = ">= 1.8"

  required_providers {
    proxmox = {
      source  = "telmate/proxmox"
      version = "3.0.2-rc04"
    }
    powerdns = {
      source  = "pan-net/powerdns"
      version = ">= 1.5"
    }
    http = {
      source  = "hashicorp/http"
      version = ">= 3.0"
    }
    null = {
      source  = "hashicorp/null"
      version = ">= 3.0"
    }
  }
}

provider "proxmox" {
  pm_api_url          = var.proxmox_api_url
  pm_api_token_id     = var.proxmox_api_token_id
  pm_api_token_secret = var.proxmox_api_token_secret
}

provider "powerdns" {
  server_url = var.powerdns_server_url
  api_key    = var.powerdns_api_key
}

# ─────────────────────────────────────────────
# Deploy a K8s-ready cluster: 3 managers + 3 workers
# ─────────────────────────────────────────────
module "k8s" {
  source = "../../modules/cluster"

  cluster_name  = "k8s-dev"
  proxmox_nodes = ["pve-node1", "pve-node2", "pve-node3"]

  manager_count = 3
  worker_count  = 3
  talla         = "S"

  ip_network         = "10.0.1"
  ip_offset_managers = 11
  ip_offset_workers  = 20
  ip_prefix          = 24
  gateway            = "10.0.1.1"
  dns_server         = "10.0.1.2"
  dns_search         = "example.com"
  network_bridge     = "vmbr0"
  template           = "ubuntu-2404-template"
  datastore          = "local-lvm"
  vm_tags            = "dev"

  proxmox_host       = var.proxmox_host
  proxmox_password   = var.proxmox_password
  ci_user            = var.ci_user
  ci_password        = var.ci_password
  ci_ssh_key         = var.ci_ssh_key
  ci_ssh_private_key = var.ci_ssh_private_key
}

# ─────────────────────────────────────────────
# Optional: DNS records via PowerDNS
# ─────────────────────────────────────────────
module "dns" {
  source = "../../modules/dns/powerdns"

  zone       = "example.com"
  server_url = var.powerdns_server_url
  api_key    = var.powerdns_api_key

  # Automatically create A records for all cluster nodes
  records = merge(
    { for k, v in module.k8s.manager_ips : k => v },
    { for k, v in module.k8s.worker_ips : k => v },
  )
}

# ─────────────────────────────────────────────
# Outputs
# ─────────────────────────────────────────────
output "manager_ips" {
  value = module.k8s.manager_ips
}

output "worker_ips" {
  value = module.k8s.worker_ips
}

output "first_manager" {
  value = module.k8s.first_manager_ip
}

output "dns_records" {
  value = module.dns.records
}
