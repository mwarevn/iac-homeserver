variable "node_name" {
  description = "Tên node vật lý trên Proxmox"
  type        = string
  default     = "pve"
}

variable "vm_name" {
  description = "Tên của máy ảo (VM)"
  type        = string
  default     = "ubuntu-server-01"
}

variable "vm_id" {
  description = "ID định danh duy nhất cho VM trên Proxmox"
  type        = number
  default     = 301
}

variable "cpu_cores" {
  description = "Số nhân CPU cấp cho VM"
  type        = number
  default     = 2
}

variable "memory_mb" {
  description = "Dung lượng RAM cấp cho VM (đơn vị MB)"
  type        = number
  default     = 2048
}

variable "datastore_id" {
  description = "Tên vùng lưu trữ ổ cứng trên Proxmox"
  type        = string
  default     = "local-lvm"
}

variable "disk_size" {
  description = "Dung lượng ổ cứng của VM (đơn vị GB)"
  type        = number
  default     = 20
}

variable "network_bridge" {
  description = "Tên card mạng ảo (Bridge) trên Proxmox"
  type        = string
  default     = "vmbr0"
}

variable "ip_address" {
  description = "Địa chỉ IPv4 kèm subnet (ví dụ: 192.168.1.150/24) hoặc 'dhcp'"
  type        = string
  default     = "192.168.1.150/24"
}

variable "gateway" {
  description = "Địa chỉ Default Gateway (để null nếu dùng DHCP)"
  type        = string
  default     = "192.168.1.1"
}

variable "dns_servers" {
  description = "Danh sách máy chủ DNS"
  type        = list(string)
  default     = ["1.1.1.1", "8.8.8.8"]
}

variable "vm_username" {
  description = "Tên tài khoản quản trị đăng nhập vào VM"
  type        = string
  default     = "ubuntu"
}

# variable "vm_password" {
#   description = "Mật khẩu đăng nhập vào VM"
#   type        = string
#   sensitive   = true
# }

variable "ssh_public_keys" {
  description = "Danh sách SSH Public Key để đăng nhập không cần mật khẩu"
  type        = list(string)
  default     = []
}
