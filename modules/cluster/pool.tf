resource "proxmox_pool" "this" {
  poolid  = var.cluster_name
  comment = "K8s cluster: ${var.cluster_name}"
}
