terraform {
  required_providers {
    proxmox = {
      source = "bpg/proxmox"
    }
    random = {
      source = "hashicorp/random"
    }
  }
}

resource "random_password" "vm_password" {
  length           = 16
  override_special = "_%@"
  special          = true
}

resource "proxmox_virtual_environment_vm" "this" {
  name        = var.vm_name
  description = var.description
  node_name   = var.node_name
  vm_id       = var.vm_id

  agent {
    enabled = true
  }

  stop_on_destroy = true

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
    # import_from  = var.image_file_id      # use for local image file
    import_from  = proxmox_download_file.ubuntu_cloud_image.id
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
        gateway = var.gateway
      }
    }

    dns {
      servers = var.dns_servers
    }

    # Note: Using user_data_file_id overrides the user_account block below in Proxmox.
    # The user_account logic has been moved directly into the cloud-config file below.
    user_data_file_id = proxmox_virtual_environment_file.user_data_cloud_config.id
  }
}

# Download the cloud image for the VM
resource "proxmox_download_file" "ubuntu_cloud_image" {
  content_type = "import"
  datastore_id = "local"
  node_name    = var.node_name
  url          = "https://cloud-images.ubuntu.com/jammy/current/jammy-server-cloudimg-amd64.img"
  # need to rename the file to *.qcow2 to indicate the actual file format for import
  file_name = "jammy-server-cloudimg-amd64.qcow2"
}

# Create file for cloud-init user-data
resource "proxmox_virtual_environment_file" "user_data_cloud_config" {
  content_type = "snippets"
  datastore_id = "local"
  node_name    = var.node_name

  source_raw {
    data = <<-EOF
    #cloud-config
    hostname: ${var.vm_name}
    timezone: America/Toronto
    users:
      - default
      - name: ${var.vm_username}
        passwd: ${random_password.vm_password.bcrypt_hash}
        lock_passwd: false
        groups:
          - sudo
        shell: /bin/bash
        ssh_authorized_keys:
          - ${join("\n          - ", var.ssh_public_keys)}
        sudo: ALL=(ALL) NOPASSWD:ALL
    package_update: true
    packages:
      - qemu-guest-agent
      - net-tools
      - curl
    runcmd:
      - systemctl enable qemu-guest-agent
      - systemctl start qemu-guest-agent
      - echo "done" > /tmp/cloud-config.done
    EOF

    file_name = "${var.vm_name}-cloud-config.yaml"
  }
}
