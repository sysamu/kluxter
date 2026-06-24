# Proxmox API
variable "proxmox_api_url" { type = string }
variable "proxmox_api_token_id" { type = string; sensitive = true }
variable "proxmox_api_token_secret" { type = string; sensitive = true }
variable "proxmox_host" { type = string; sensitive = true }
variable "proxmox_password" { type = string; sensitive = true }

# Cloud-init
variable "ci_user" { type = string; sensitive = true }
variable "ci_password" { type = string; sensitive = true }
variable "ci_ssh_key" { type = string; sensitive = true }
variable "ci_ssh_private_key" { type = string; sensitive = true }

# PowerDNS (optional — remove if not using dns module)
variable "powerdns_server_url" { type = string; default = "" }
variable "powerdns_api_key" { type = string; sensitive = true; default = "" }
