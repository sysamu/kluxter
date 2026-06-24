# ─────────────────────────────────────────────
# Proxmox connection
# ─────────────────────────────────────────────
variable "proxmox_node" {
  description = "Target Proxmox node name"
  type        = string
}

variable "pool_name" {
  description = "Proxmox resource pool to assign the VM to"
  type        = string
  default     = null
}

variable "proxmox_host" {
  description = "Proxmox host IP/hostname used as SSH bastion"
  type        = string
  sensitive   = true
}

variable "proxmox_password" {
  description = "Proxmox root password for SSH bastion"
  type        = string
  sensitive   = true
}

# ─────────────────────────────────────────────
# VM identity
# ─────────────────────────────────────────────
variable "hostname" {
  description = "VM hostname"
  type        = string
}

variable "description" {
  description = "VM description shown in Proxmox UI"
  type        = string
  default     = ""
}

variable "vm_tags" {
  description = "Comma-separated tags for the VM"
  type        = string
  default     = ""
}

variable "template" {
  description = "Proxmox template to clone"
  type        = string
}

# ─────────────────────────────────────────────
# Compute
# ─────────────────────────────────────────────
variable "cpu_cores" {
  type    = number
  default = 1
}

variable "cpu_sockets" {
  type    = number
  default = 1
}

variable "cpu_vcpu" {
  type    = number
  default = 1
}

variable "cpu_type" {
  type    = string
  default = "kvm64"
}

variable "numa" {
  type    = bool
  default = false
}

variable "ram" {
  description = "Memory in MB"
  type        = number
  default     = 1024
}

variable "balloon" {
  description = "Minimum memory balloon in MB (0 = disabled)"
  type        = number
  default     = 0
}

# ─────────────────────────────────────────────
# Disk
# ─────────────────────────────────────────────
variable "disk_size" {
  description = "Root disk size in GB"
  type        = number
  default     = 20
}

variable "datastore" {
  description = "Proxmox storage ID"
  type        = string
  default     = "local"
}

variable "disk_cache" {
  description = "Disk cache mode (none, writeback, writethrough, unsafe, directsync)"
  type        = string
  default     = "writeback"
}

# ─────────────────────────────────────────────
# Network
# ─────────────────────────────────────────────
variable "network_bridge" {
  type    = string
  default = "vmbr0"
}

variable "network_model" {
  type    = string
  default = "virtio"
}

variable "network_queues" {
  type    = number
  default = 1
}

variable "ip" {
  description = "Static IP address (without prefix), e.g. 10.0.1.10"
  type        = string
}

variable "ip_prefix" {
  description = "CIDR prefix length, e.g. 24"
  type        = number
  default     = 24
}

variable "gateway" {
  type = string
}

variable "dns_server" {
  type    = string
  default = "1.1.1.1"
}

variable "dns_search" {
  type    = string
  default = ""
}

# ─────────────────────────────────────────────
# Cloud-init / guest credentials
# ─────────────────────────────────────────────
variable "ci_user" {
  description = "Cloud-init username"
  type        = string
  sensitive   = true
}

variable "ci_password" {
  description = "Cloud-init password"
  type        = string
  sensitive   = true
}

variable "ci_ssh_key" {
  description = "Cloud-init SSH public key"
  type        = string
  sensitive   = true
}

variable "ci_ssh_private_key" {
  description = "SSH private key for provisioner connections"
  type        = string
  sensitive   = true
}

variable "ci_upgrade" {
  description = "Run package upgrade on first boot via cloud-init"
  type        = bool
  default     = true
}

variable "onboot" {
  type    = bool
  default = true
}
