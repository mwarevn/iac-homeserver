output "ip_address" {
  value = split("/", var.ip_address)[0]
}

output "username" {
  value = "root"
}

output "password" {
  value     = random_password.lxc_password.result
  sensitive = true
}
