locals {

  standard_ssh_keys = [trimspace(file(pathexpand(var.ssh_public_key_path)))]

  lxc_containers = {
    "LXC-ReverseProxy" = {
      vm_id      = 201
      cores      = 2
      memory     = 512
      disk_size  = 2
      ip_address = "192.168.2.201/24"
      gateway    = "192.168.2.1"
      description = "Reverse Proxy LXC container"
    }
    "LXC-DNS-Resolver" = {
      vm_id      = 202
      cores      = 2
      memory     = 512
      disk_size  = 2
      ip_address = "192.168.2.202/24"
      gateway    = "192.168.2.1"
      description = "AdGuard Home LXC container"
    }
    "LXC-RemoteServer" = {
      vm_id      = 203
      cores      = 2
      memory     = 512
      disk_size  = 2
      ip_address = "192.168.2.203/24"
      gateway    = "192.168.2.1"
      description = "RustDesk LXC container"
    }
    "LXC-Tools" = {
      vm_id      = 204
      cores      = 1
      memory     = 512
      disk_size  = 1
      ip_address = "dhcp"
      gateway    = null
      description = "Tools LXC container"
    }
  }

  virtual_machines = {
    "VM-PasswordManager" = {
        vm_id      = 301
        vm_name    = "VM-PasswordManager"
        description = "Password Manager VM"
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