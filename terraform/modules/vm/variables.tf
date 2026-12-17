variable "vm_id" {
  description = "Proxmox VMID"
  type        = number
}

variable "vm_name" {
  description = "VM name"
  type        = string
}

variable "description" {
  description = "VM description"
  type        = string
}

variable "node_name" {
  description = "Proxmox node name"
  type        = string
}

variable "cpu_cores" {
  description = "Number of CPU cores"
  type        = number
}

variable "memory_mb" {
  description = "Memory in MB"
  type        = number
}

variable "datastore_id" {
  description = "Datastore ID for disks"
  type        = string
}

variable "disk_size" {
  description = "Disk size in GB"
  type        = number
}

variable "image_file_id" {
  description = "Cloud image file ID in Proxmox datastore"
  type        = string
}

variable "network_bridge" {
  description = "Network bridge"
  type        = string
}

variable "ip_address" {
  description = "IPv4 address with CIDR or 'dhcp'"
  type        = string
}

variable "gateway" {
  description = "Gateway IPv4 address"
  type        = string
}

variable "dns_servers" {
  description = "List of DNS servers"
  type        = list(string)
}

variable "vm_username" {
  description = "Cloud-init user name"
  type        = string
}

variable "tags" {
  description = "Tags for the VM"
  type        = list(string)
  default     = []
}

variable "snippet_datastore" {
  description = "Datastore ID for cloud-init snippets"
  type        = string
  default     = "local"
}

variable "timezone" {
  description = "Cloud-init timezone"
  type        = string
  default     = "Asia/Hanoi"
}

variable "ssh_public_key" {
  description = " SSH public key"
  type        = string
}