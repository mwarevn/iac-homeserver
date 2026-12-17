terraform {
  required_version = ">= 1.6.0"
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = ">= 0.60.0"
    }
    random = {
      source  = "hashicorp/random"
      version = ">= 3.6.0"
    }
    local = {
      source  = "hashicorp/local"
      version = ">= 2.4.0"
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

data "local_file" "ssh_public_key" {
  filename = "~/.ssh/id_ed25519.pub"
}

resource "proxmox_download_file" "ubuntu_cloud_image" {
  for_each = local.vm_node_names

  content_type = "import"
  datastore_id = local.proxmox_defaults.import_datastore
  node_name    = each.value
  url          = local.proxmox_defaults.ubuntu_image_url
  file_name    = local.proxmox_defaults.ubuntu_image_name

  overwrite_unmanaged = true
}

# =============================================================================
# LXC module
# =============================================================================
module "lxc" {
  source   = "./modules/lxc"
  for_each = local.lxc_containers

  vm_id              = each.value.vm_id
  hostname           = each.value.hostname
  description        = each.value.description
  node_name          = each.value.node_name
  cores              = each.value.cores
  memory             = each.value.memory
  disk_size          = each.value.disk_size
  datastore_id       = each.value.datastore_id
  network_bridge     = each.value.network_bridge
  ip_address         = each.value.ip_address
  gateway            = each.value.gateway
  dns_servers        = each.value.dns_servers
  template_file_id   = each.value.template_file_id
  os_type            = each.value.os_type
  tags               = try(each.value.tags, [])
  startup_order      = try(each.value.startup_order, 3)
  startup_up_delay   = try(each.value.startup_up_delay, 60)
  startup_down_delay = try(each.value.startup_down_delay, 60)
  ssh_public_keys    = []
}

# =============================================================================
# VM module
# =============================================================================
module "vm" {
  source   = "./modules/vm"
  for_each = local.virtual_machines

  vm_id            = each.value.vm_id
  vm_name          = each.value.vm_name == null ? "ubuntu" : each.value.vm_name
  description      = each.value.description
  node_name        = each.value.node_name
  cpu_cores        = each.value.cpu_cores
  memory_mb        = each.value.memory_mb
  datastore_id     = each.value.datastore_id
  disk_size        = each.value.disk_size
  image_file_id    = proxmox_download_file.ubuntu_cloud_image[each.value.node_name].id
  network_bridge   = each.value.network_bridge
  ip_address       = each.value.ip_address
  gateway          = each.value.gateway
  dns_servers      = each.value.dns_servers
  vm_username      = each.value.vm_username
  tags             = try(each.value.tags, [])
  snippet_datastore = local.proxmox_defaults.snippet_datastore
  timezone         = local.proxmox_defaults.timezone
  ssh_public_key   = data.local_file.ssh_public_key.content
}