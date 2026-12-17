terraform {
  required_providers {
    proxmox = { source = "bpg/proxmox" }
    random  = { source = "hashicorp/random" }
  }
}

resource "random_password" "lxc_password" {
  length           = 16
  override_special = "_%@"
  special          = true
  keepers = {
    vm_id = var.vm_id
  }
}

resource "proxmox_virtual_environment_container" "this" {
  description  = var.description
  node_name    = var.node_name
  vm_id        = var.vm_id
  unprivileged = true
  tags         = var.tags

  features {
    nesting = true
  }

  cpu {
    cores = var.cores
  }

  memory {
    dedicated = var.memory
  }

  initialization {
    hostname = var.hostname

    ip_config {
      ipv4 {
        address = var.ip_address
        gateway = var.ip_address == "dhcp" ? null : var.gateway
      }
    }

    dns {
      servers = var.dns_servers
    }

    user_account {
      keys     = var.ssh_public_keys
      password = random_password.lxc_password.result
    }
  }

  network_interface {
    name   = "eth0"
    bridge = var.network_bridge
  }

  disk {
    datastore_id = var.datastore_id
    size         = var.disk_size
  }

  operating_system {
    template_file_id = var.template_file_id
    type             = var.os_type
  }

  startup {
    order      = var.startup_order
    up_delay   = var.startup_up_delay
    down_delay = var.startup_down_delay
  }
}