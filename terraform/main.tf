terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
    }
  }
}

provider "proxmox" {
  endpoint = var.proxmox_endpoint
  username = var.proxmox_username
  password = var.proxmox_password
  insecure = true

  ssh {
    agent = true
    # username = "root"  # required when using api_token
  }
}

locals {

  standard_ssh_keys = [trimspace(file(pathexpand(var.ssh_public_key_path)))]

  lxc_containers = {
    "LXC-Adguard-test" = {
      vm_id      = 201
      cores      = 2
      memory     = 512
      disk_size  = 3
      ip_address = "192.168.1.201/24"
      gateway    = "192.168.1.1"
      description = "AdGuard Home LXC container"
    }
    "LXC-Rustdesk-test" = {
      vm_id      = 202
      cores      = 2
      memory     = 512
      disk_size  = 2
      ip_address = "192.168.1.202/24"
      gateway    = "192.168.1.1"
      description = "RustDesk LXC container"
    }
    "LXC-Tools" = {
      vm_id      = 203
      cores      = 1
      memory     = 512
      disk_size  = 1
      ip_address = "dhcp"
      gateway    = null
      description = "Tools LXC container"
    }
  }

  virtual_machines = {
    "VM-Vault-Test" = {
        vm_id      = 301
        vm_name    = "VM-Vault"
        description = "Vault VM"
        node_name  = "pve"
        cpu_cores  = 2
        memory_mb     = 2048
        datastore_id = "local-lvm"
        disk_size  = 20
        network_bridge = "vmbr0"
        ip_address = "dhcp"
        gateway    = null
        dns_servers = ["1.1.1.1"]
        vm_username = "vaultuser"
        vm_password = "vaultpassword"
        ssh_public_keys = [""]
    }
  }
}

module "lxc" {
  source   = "./modules/lxc"
  for_each = local.lxc_containers

  node_name        = "pve"
  vm_id            = each.value.vm_id
  hostname         = each.key
  cores            = each.value.cores
  memory           = each.value.memory
  disk_size        = each.value.disk_size
  ip_address       = each.value.ip_address
  gateway          = each.value.gateway
  ssh_public_keys  = local.standard_ssh_keys
  template_file_id = "local:vztmpl/debian-13-standard_13.6-1_amd64.tar.zst"
  os_type          = "debian"
}

module "vm" {
  source   = "./modules/vm"
  for_each = local.virtual_machines

  node_name       = "pve"
  vm_name         = each.key
  description     = "Managed by Terraform"
  vm_id           = each.value.vm_id
  cpu_cores       = each.value.cpu_cores
  memory_mb       = each.value.memory_mb
  datastore_id    = "local-lvm"
  disk_size       = each.value.disk_size
  image_file_id   = "local:import/jammy-server-cloudimg-amd64.qcow2"
  network_bridge  = "vmbr0"
  ip_address      = each.value.ip_address
  gateway         = each.value.gateway
  dns_servers     = ["1.1.1.1", "8.8.8.8"]
  vm_username     = each.value.vm_username
  ssh_public_keys = local.standard_ssh_keys
}

resource "local_file" "ansible_inventory" {
  filename = "${path.module}/ansible/inventory.ini"
  content  = <<-EOT
    [lxc_containers]
    %{for name, inst in module.lxc~}
    ${name} ansible_host=${inst.ip_address} ansible_user=${inst.username}
    %{endfor~}

    [virtual_machines]
    %{for name, inst in module.vm~}
    ${name} ansible_host=${inst.ip_address} ansible_user=${inst.username}
    %{endfor~}

    [all:vars]
    ansible_ssh_private_key_file=${var.ssh_private_key_path}
    ansible_ssh_common_args='-o StrictHostKeyChecking=no'
  EOT
}


// exprort passwds
output "emergency_passwords" {
  sensitive = true
  value = {
    lxc = { for k, v in module.lxc : k => v.password }
    vm  = { for k, v in module.vm : k => v.password }
  }
}

