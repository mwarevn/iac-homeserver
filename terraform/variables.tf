variable "proxmox_endpoint" { type = string }
variable "proxmox_username" { type = string }
variable "proxmox_password" { type = string }

variable "ssh_public_key_path" {
  description = "Đường dẫn tới file SSH Public Key trên máy"
  type        = string
  default     = "~/.ssh/id_ed25519.pub"
}

variable "ssh_private_key_path" {
  description = "Đường dẫn tới file SSH Private Key cho Ansible"
  type        = string
  default     = "~/.ssh/id_ed25519"
}
