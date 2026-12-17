variable "vm_id" {
  description = "Proxmox VMID for the container"
  type        = number
}

variable "hostname" {
  description = "Container hostname"
  type        = string
}

variable "description" {
  description = "Container description"
  type        = string
}

variable "node_name" {
  description = "Proxmox node name"
  type        = string
}

variable "cores" {
  description = "Number of CPU cores"
  type        = number
}

variable "memory" {
  description = "Memory in MB"
  type        = number
}

variable "disk_size" {
  description = "Disk size in GB"
  type        = number
}

variable "datastore_id" {
  description = "Datastore ID for disk"
  type        = string
}

variable "network_bridge" {
  description = "Network bridge (e.g. vmbr0)"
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
  default     = ["1.1.1.1"]
}

variable "ssh_public_keys" {
  description = "List of SSH public keys for root"
  type        = list(string)
}

variable "template_file_id" {
  description = "OS template file ID"
  type        = string
}

variable "os_type" {
  description = "OS type (e.g. debian, ubuntu)"
  type        = string
}

variable "tags" {
  description = "Tags for the container"
  type        = list(string)
  default     = []
}

variable "startup_order" {
  description = "Startup order"
  type        = number
  default     = 3
}

variable "startup_up_delay" {
  description = "Startup up delay (seconds)"
  type        = number
  default     = 60
}

variable "startup_down_delay" {
  description = "Startup down delay (seconds)"
  type        = number
  default     = 60
}