output "manager_ips" {
  description = "Map of manager hostname → IP"
  value       = { for k, v in local.managers : k => v.ip }
}

output "worker_ips" {
  description = "Map of worker hostname → IP"
  value       = { for k, v in local.workers : k => v.ip }
}

output "all_nodes" {
  description = "Map of all nodes with IP and role"
  value       = local.all_nodes
}

output "first_manager_ip" {
  description = "IP of the first manager node (for K3s init and kubeconfig)"
  value       = local.managers["${var.cluster_name}-mgr-1"].ip
}

output "all_hostnames" {
  description = "List of all node hostnames"
  value       = keys(local.all_nodes)
}

output "pool_name" {
  description = "Proxmox pool name"
  value       = proxmox_pool.this.poolid
}
