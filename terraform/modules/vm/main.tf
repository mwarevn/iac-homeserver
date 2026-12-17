terraform {
  required_providers {
    proxmox = { source = "bpg/proxmox" }
    random  = { source = "hashicorp/random" }
  }
}

# =============================================================================
# Cloud-init user-data (snippet)
# =============================================================================
resource "proxmox_virtual_environment_file" "user_data_cloud_config" {
  content_type = "snippets"
  datastore_id = "local"
  node_name    = var.node_name

  source_raw {
    data = <<-EOF
      #cloud-config
      hostname: ${lower(var.vm_name)}
      timezone: ${var.timezone}
      users:
        - default
        - name: ${var.vm_username}
          passwd: ${random_password.vm_password.bcrypt_hash}
          lock_passwd: false
          groups:
            - sudo
          shell: /bin/bash
          ssh_authorized_keys:
            - ${trimspace(var.ssh_public_key)}
          sudo: ALL=(ALL) NOPASSWD:ALL
      package_update: false
      packages:
        - qemu-guest-agent
        - net-tools
        - curl
      runcmd:
        - systemctl enable qemu-guest-agent
        - systemctl start qemu-guest-agent
        - udevadm trigger --subsystem-match=virtio-ports --attr-match=name=org.qemu.guest_agent.0 || true
        - echo "done" > /tmp/cloud-config.done
    EOF

    file_name = "user-data-cloud-config.yaml"
  }
}

# =============================================================================
# VM
# =============================================================================
resource "proxmox_virtual_environment_vm" "this" {
  name        = var.vm_name
  node_name   = var.node_name
  vm_id       = var.vm_id

  description = var.description
  tags        = var.tags

  agent {
    enabled = true
  }

  stop_on_destroy = false

  cpu {
    cores   = var.cpu_cores
    sockets = 1
    type    = "host"
  }

  memory {
    dedicated = var.memory_mb
  }

  disk {
    datastore_id = var.datastore_id
    import_from  = var.image_file_id
    interface    = "virtio0"
    iothread     = true
    discard      = "on"
    size         = var.disk_size
  }

  network_device {
    bridge = var.network_bridge
    model  = "virtio"
  }

  initialization {
    datastore_id = var.datastore_id

    ip_config {
      ipv4 {
        address = var.ip_address
        gateway = var.ip_address == "dhcp" ? null : var.gateway
      }
    }

    dns {
      servers = var.dns_servers
    }

    # user_data_file_id overrides the user_account block.
    user_data_file_id = proxmox_virtual_environment_file.user_data_cloud_config.id
  }
}

# =============================================================================
# Random password
# =============================================================================
resource "random_password" "vm_password" {
  length           = 16
  override_special = "_%@"
  special          = true
  keepers = {
    vm_id = var.vm_id
  }
}