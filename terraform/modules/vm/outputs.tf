output "ip_address" {
  value = split("/", var.ip_address)[0]
}

output "username" {
  value = var.vm_username
}

output "password" {
  value     = random_password.vm_password.result
  sensitive = true
}
