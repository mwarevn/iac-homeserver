variable "node_name"        { type = string }
variable "vm_id"            { type = number }
variable "hostname"         { type = string }
variable "cores"            { type = number }
variable "memory"           { type = number }
variable "disk_size"        { type = number }
variable "ip_address"       { type = string }
variable "gateway"          { type = string }
variable "ssh_public_keys"  { type = list(string) }
variable "template_file_id" { type = string }
variable "os_type"          { type = string }

variable "dns_servers"      {
    type = list(string)
    default = ["1.1.1.1"]
}