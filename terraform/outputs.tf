# =============================================================================
# Ansible inventory
# =============================================================================
resource "local_file" "ansible_inventory" {
  filename = "${path.module}/../ansible/inventory.ini"
  content  = <<-EOT
    [lxc_containers]
    %{for name, inst in module.lxc~}
    ${name} ansible_host=${inst.ip_address} ansible_user=${inst.username}
    %{endfor~}

    [virtual_machines]
    %{for name, inst in module.vm~}
    ${name} ansible_host=${inst.vm_ipv4_address} ansible_user=${inst.username}
    %{endfor~}

    [all:vars]
    ansible_ssh_private_key_file=${var.ssh_private_key_path}
    ansible_ssh_common_args='-o StrictHostKeyChecking=no'
  EOT
}

# =============================================================================
# Emergency passwords (sensitive)
# =============================================================================
output "emergency_passwords" {
  description = "Emergency root passwords for LXC containers and VMs"
  sensitive   = true
  value = {
    lxc = { for k, v in module.lxc : k => v.password }
    vm  = { for k, v in module.vm : k => v.password }
  }
}