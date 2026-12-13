variable "node_name" {
  type    = string
  default = "pve"
}

variable "vm_id" {
  type = number
}

variable "hostname" {
  type = string
}

variable "description" {
  type    = string
  default = ""
}

variable "cores" {
  type    = number
  default = 1
}

variable "memory" {
  type    = number
  default = 512
}

variable "disk_size" {
  type    = number
  default = 8
}

variable "ip_address" {
  type    = string
  default = "dhcp"
}

variable "gateway" {
  type    = string
  default = null
}

variable "template_file_id" {
  type    = string
  default = "local:vztmpl/debian-13-standard_13.6-1_amd64.tar.zst"
}

variable "os_type" {
  type    = string
  default = "debian"
}
