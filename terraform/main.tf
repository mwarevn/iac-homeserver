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

  vm = {
    "VM-Vault" = {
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

  node_name  = "pve"
  vm_id      = each.value.vm_id
  hostname   = each.key
  cores      = each.value.cores
  memory     = each.value.memory
  disk_size  = each.value.disk_size
  ip_address = each.value.ip_address
  gateway    = each.value.gateway
  description = each.value.description
}

module "vm" {
  source   = "./modules/vm"
  for_each = local.vm

  node_name  = "pve"
  vm_id      = each.value.vm_id
  vm_name    = each.value.vm_name
  cpu_cores  = each.value.cpu_cores
  memory_mb     = each.value.memory_mb
  datastore_id = each.value.datastore_id
  disk_size  = each.value.disk_size
  network_bridge = each.value.network_bridge
  ip_address = each.value.ip_address
  gateway    = each.value.gateway
  dns_servers = each.value.dns_servers
  vm_username = each.value.vm_username
  ssh_public_keys = each.value.ssh_public_keys
}

# Xuất toàn bộ thông tin đăng nhập của cả 3 LXC
output "lxc_credentials" {
  sensitive = true
  value = {
    for name, mod in module.lxc : name => {
      password    = mod.password
      private_key = mod.private_key
      public_key  = mod.public_key
    }
  }
}

