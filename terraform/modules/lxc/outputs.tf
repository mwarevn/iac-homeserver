output "ip_address" {
  description = "Container IPv4 address (without CIDR)"
  value       = var.ip_address == "dhcp" ? "dhcp" : split("/", var.ip_address)[0]
}

output "username" {
  description = "Container SSH username"
  value       = "root"
}

output "password" {
  description = "Container root password"
  value       = random_password.lxc_password.result
  sensitive   = true
}