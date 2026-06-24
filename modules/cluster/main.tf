locals {
  size = var.tallas[var.talla]

  managers = {
    for i in range(var.manager_count) : "${var.cluster_name}-mgr-${i + 1}" => {
      ip           = "${var.ip_network}.${var.ip_offset_managers + i}"
      proxmox_node = var.proxmox_nodes[i % length(var.proxmox_nodes)]
      role         = "manager"
    }
  }

  workers = {
    for i in range(var.worker_count) : "${var.cluster_name}-wrk-${i + 1}" => {
      ip           = "${var.ip_network}.${var.ip_offset_workers + i}"
      proxmox_node = var.proxmox_nodes[i % length(var.proxmox_nodes)]
      role         = "worker"
    }
  }

  all_nodes = merge(local.managers, local.workers)
}

module "managers" {
  source   = "../vm"
  for_each = local.managers

  proxmox_node     = each.value.proxmox_node
  proxmox_host     = var.proxmox_host
  proxmox_password = var.proxmox_password

  hostname    = each.key
  ip          = each.value.ip
  description = "${var.cluster_name} K8s manager"
  vm_tags     = join(",", compact([var.vm_tags, var.cluster_name, "k8s", "manager"]))
  template    = var.template

  cpu_cores      = local.size.cpu_cores
  cpu_sockets    = 1
  cpu_vcpu       = local.size.cpu_cores
  cpu_type       = "kvm64"
  numa           = false
  ram            = local.size.ram
  balloon        = 0
  disk_size      = local.size.disk_size
  disk_cache     = "writeback"
  datastore      = var.datastore
  network_bridge = var.network_bridge
  network_model  = "virtio"
  network_queues = local.size.cpu_cores
  ip_prefix      = var.ip_prefix
  gateway        = var.gateway
  dns_server     = var.dns_server
  dns_search     = var.dns_search

  ci_user            = var.ci_user
  ci_password        = var.ci_password
  ci_ssh_key         = var.ci_ssh_key
  ci_ssh_private_key = var.ci_ssh_private_key

  pool_name = proxmox_pool.this.poolid
}

module "workers" {
  source   = "../vm"
  for_each = local.workers

  proxmox_node     = each.value.proxmox_node
  proxmox_host     = var.proxmox_host
  proxmox_password = var.proxmox_password

  hostname    = each.key
  ip          = each.value.ip
  description = "${var.cluster_name} K8s worker"
  vm_tags     = join(",", compact([var.vm_tags, var.cluster_name, "k8s", "worker"]))
  template    = var.template

  cpu_cores      = local.size.cpu_cores
  cpu_sockets    = 1
  cpu_vcpu       = local.size.cpu_cores
  cpu_type       = "kvm64"
  numa           = false
  ram            = local.size.ram
  balloon        = 0
  disk_size      = local.size.disk_size
  disk_cache     = "writeback"
  datastore      = var.datastore
  network_bridge = var.network_bridge
  network_model  = "virtio"
  network_queues = local.size.cpu_cores
  ip_prefix      = var.ip_prefix
  gateway        = var.gateway
  dns_server     = var.dns_server
  dns_search     = var.dns_search

  ci_user            = var.ci_user
  ci_password        = var.ci_password
  ci_ssh_key         = var.ci_ssh_key
  ci_ssh_private_key = var.ci_ssh_private_key

  pool_name = proxmox_pool.this.poolid
}
