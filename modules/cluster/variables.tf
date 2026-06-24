# ─────────────────────────────────────────────
# Cluster identity
# ─────────────────────────────────────────────
variable "cluster_name" {
  description = "Cluster name — used as hostname prefix, pool name, and tags (e.g. k8s-dev)"
  type        = string
}

# ─────────────────────────────────────────────
# Topology
# ─────────────────────────────────────────────
variable "manager_count" {
  description = "Number of manager (control plane) nodes"
  type        = number
  default     = 3

  validation {
    condition     = var.manager_count >= 1 && var.manager_count <= 5
    error_message = "manager_count must be between 1 and 5."
  }
}

variable "worker_count" {
  description = "Number of worker nodes"
  type        = number
  default     = 3

  validation {
    condition     = var.worker_count >= 1 && var.worker_count <= 10
    error_message = "worker_count must be between 1 and 10."
  }
}

variable "talla" {
  description = "VM size: S, M, L, or XL — applied uniformly to all nodes"
  type        = string
  default     = "S"

  validation {
    condition     = contains(keys(var.tallas), var.talla)
    error_message = "talla must be one of the keys defined in var.tallas."
  }
}

variable "tallas" {
  description = "Map of size presets. Override to define custom sizes."
  type = map(object({
    cpu_cores = number
    ram       = number
    disk_size = number
  }))
  default = {
    S  = { cpu_cores = 2, ram = 2048, disk_size = 30 }
    M  = { cpu_cores = 4, ram = 4096, disk_size = 50 }
    L  = { cpu_cores = 8, ram = 8192, disk_size = 80 }
    XL = { cpu_cores = 16, ram = 16384, disk_size = 120 }
  }
}

# ─────────────────────────────────────────────
# Node placement
# ─────────────────────────────────────────────
variable "proxmox_nodes" {
  description = "List of Proxmox node names for round-robin placement"
  type        = list(string)
}

# ─────────────────────────────────────────────
# Networking
# ─────────────────────────────────────────────
variable "ip_network" {
  description = "Network prefix for IPs (e.g. 192.168.60)"
  type        = string
}

variable "ip_offset_managers" {
  description = "Last octet offset for first manager (e.g. 11 → .11, .12, .13)"
  type        = number
  default     = 11
}

variable "ip_offset_workers" {
  description = "Last octet offset for first worker (e.g. 20 → .20, .21, .22)"
  type        = number
  default     = 20
}

variable "ip_prefix" {
  description = "CIDR prefix length"
  type        = number
  default     = 24
}

variable "gateway" {
  description = "Default gateway"
  type        = string
}

variable "dns_server" {
  type    = string
  default = "1.1.1.1"
}

variable "dns_search" {
  type    = string
  default = ""
}

variable "network_bridge" {
  type    = string
  default = "vmbr0"
}

# ─────────────────────────────────────────────
# VM defaults
# ─────────────────────────────────────────────
variable "template" {
  description = "Proxmox template to clone"
  type        = string
}

variable "datastore" {
  type    = string
  default = "local"
}

variable "vm_tags" {
  description = "Base tags for all VMs (cluster-specific tags are added automatically)"
  type        = string
  default     = ""
}

# ─────────────────────────────────────────────
# Proxmox connection (pass-through to vm module)
# ─────────────────────────────────────────────
variable "proxmox_host" {
  type      = string
  sensitive = true
}

variable "proxmox_password" {
  type      = string
  sensitive = true
}

# ─────────────────────────────────────────────
# Cloud-init credentials (pass-through to vm module)
# ─────────────────────────────────────────────
variable "ci_user" {
  type      = string
  sensitive = true
}

variable "ci_password" {
  type      = string
  sensitive = true
}

variable "ci_ssh_key" {
  type      = string
  sensitive = true
}

variable "ci_ssh_private_key" {
  type      = string
  sensitive = true
}
