output "id" {
  description = "Proxmox VM ID"
  value       = proxmox_vm_qemu.this.id
}

output "hostname" {
  description = "VM hostname"
  value       = proxmox_vm_qemu.this.name
}

output "ip" {
  description = "Configured IP address"
  value       = var.ip
}
