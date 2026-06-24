resource "proxmox_vm_qemu" "this" {
  name        = var.hostname
  description = var.description
  target_node = var.proxmox_node
  pool        = var.pool_name
  tags        = var.vm_tags

  clone   = var.template
  agent   = 1
  onboot  = var.onboot
  hotplug = "disk,network,usb"

  cpu {
    cores   = var.cpu_cores
    sockets = var.cpu_sockets
    vcores  = var.cpu_vcpu
    type    = var.cpu_type
    numa    = var.numa
  }

  memory  = var.ram
  balloon = var.balloon

  network {
    id     = 0
    bridge = var.network_bridge
    model  = var.network_model
    queues = var.network_queues
  }

  serial {
    id   = 0
    type = "socket"
  }

  scsihw = "virtio-scsi-single"

  disks {
    scsi {
      scsi0 {
        disk {
          size    = "${var.disk_size}G"
          storage = var.datastore
          cache   = var.disk_cache
        }
      }
      scsi1 {
        cloudinit {
          storage = var.datastore
        }
      }
    }
  }

  lifecycle {
    ignore_changes = [target_node]
  }

  bootdisk = "scsi0"
  boot     = "order=scsi0"
  os_type  = "cloud-init"
  qemu_os  = "l26"

  ipconfig0    = "ip=${var.ip}/${var.ip_prefix},gw=${var.gateway}"
  nameserver   = var.dns_server
  searchdomain = var.dns_search

  ciuser     = var.ci_user
  cipassword = var.ci_password
  sshkeys    = var.ci_ssh_key
  ciupgrade  = var.ci_upgrade
}
