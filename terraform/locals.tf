locals {

  # ssh_public_keys = [trimspace(file(pathexpand(var.ssh_public_key_path)))]

  proxmox_defaults = {
    timezone           = "Asia/Hanoi"
    snippet_datastore  = "local"
    import_datastore   = "local"
    ubuntu_image_url   = "https://cloud-images.ubuntu.com/jammy/current/jammy-server-cloudimg-amd64.img"
    ubuntu_image_name  = "jammy-server-cloudimg-amd64.qcow2"
  }

  # ===========================================================================
  # LXC containers
  lxc_containers = {
    # "LXC-ReverseProxy" = {
    #   vm_id            = 201
    #   hostname         = "LXC-ReverseProxy"
    #   description      = "Reverse Proxy LXC container"
    #   node_name        = "pve"
    #   cores            = 2
    #   memory           = 512
    #   disk_size        = 2
    #   datastore_id     = "local-lvm"
    #   network_bridge   = "vmbr0"
    #   ip_address       = "192.168.2.201/24"
    #   gateway          = "192.168.2.1"
    #   dns_servers      = ["1.1.1.1", "1.0.0.1"]
    #   template_file_id = "local:vztmpl/debian-13-standard_13.6-1_amd64.tar.zst"
    #   os_type          = "debian"
    #   tags             = ["reverseproxy", "terraform"]
    #   startup_order    = 3
    #   startup_up_delay = 60
    #   startup_down_delay = 60
    # }
  }

  # ===========================================================================
  # Virtual machines

  virtual_machines = {
    "VM-Homestack" = {
      vm_id            = 201
      vm_name          = "VM-Homestack"
      description      = "Homestack virtual machine"
      node_name        = "pve2"
      cpu_cores        = 2
      memory_mb        = 6144
      datastore_id     = "local-lvm"
      disk_size        = 64
      network_bridge   = "vmbr0"
      ip_address       = "192.168.2.69/24"
      gateway          = "192.168.2.1"
      dns_servers      = ["1.1.1.1", "1.0.0.1"]
      vm_username      = "x"
      tags             = ["homestack"]
    }

    "VM-Vaultwarden" = {
      # isolate from homestack vm for security reasons
      vm_id            = 202
      vm_name          = "VM-Vaultwarden"
      description      = "Vaultwarden virtual machine"
      node_name        = "pve2"
      cpu_cores        = 1
      memory_mb        = 2048
      datastore_id     = "local-lvm"
      disk_size        = 16
      network_bridge   = "vmbr0"
      ip_address       = "dhcp"
      gateway          = "192.168.2.1"
      dns_servers      = ["1.1.1.1", "1.0.0.1"]
      vm_username      = "x"
      tags             = ["vaultwarden"]
    }


    # "VM-Test" = {
    #   # isolate from homestack vm for security reasons
    #   vm_id            = null
    #   vm_name          = null
    #   description      = null
    #   node_name        = "pve2"
    #   cpu_cores        = 1
    #   memory_mb        = 2048
    #   datastore_id     = "local-lvm"
    #   disk_size        = 16
    #   network_bridge   = "vmbr0"
    #   ip_address       = "dhcp"
    #   gateway          = "dhcp"
    #   dns_servers      = ["1.1.1.1", "1.0.0.1"]
    #   vm_username      = "x"
    #   tags             = ["test"]
    # }
  }

  # ===========================================================================
  # Derived values
  # root node name
  vm_node_names = toset([for vm in values(local.virtual_machines) : vm.node_name])
}