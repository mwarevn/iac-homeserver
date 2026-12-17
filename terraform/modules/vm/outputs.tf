output "vm_ipv4_address" {
  value = proxmox_virtual_environment_vm.this.ipv4_addresses[1][0]
}


output "username" {
  description = "Cloud-init username"
  value       = var.vm_username
}

output "password" {
  description = "Cloud-init user password"
  value       = random_password.vm_password.result
  sensitive   = true
}