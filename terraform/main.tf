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

