# =============================================================================
# Provider / Auth
# =============================================================================
variable "proxmox_endpoint" {
  description = "Proxmox API endpoint (e.g. https://pve.example.com:8006)"
  type        = string
}

variable "proxmox_username" {
  description = "Proxmox API username (e.g. root@pam)"
  type        = string
}

variable "proxmox_password" {
  description = "Proxmox API password"
  type        = string
  sensitive   = true
}

# =============================================================================
# SSH
# =============================================================================
variable "ssh_public_key_path" {
  description = "Path to SSH public key on the local machine"
  type        = string
  default     = "~/.ssh/id_ed25519.pub"
}

variable "ssh_private_key_path" {
  description = "Path to SSH private key for Ansible"
  type        = string
  default     = "~/.ssh/id_ed25519"
}