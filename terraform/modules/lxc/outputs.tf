output "password" {
  value     = random_password.lxc_password.result
  sensitive = true
}

output "private_key" {
  value     = tls_private_key.lxc_key.private_key_pem
  sensitive = true
}

output "public_key" {
  value = tls_private_key.lxc_key.public_key_openssh
}
