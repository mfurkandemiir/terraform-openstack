variable "nodes" {
  type = map(object({
    role        = string
    vcpu        = number
    memory      = number
    mgmt_ip     = string
    provider_ip = string
    storage_ip  = string
    osd_count   = number
    osd_size    = number
  }))
}

variable "pool_name" {
  type = string
}

variable "os_volume_ids" {
  type = map(string)
}

variable "osd_volume_ids" {
  type = map(list(string))
}

variable "mgmt_network_id" {
  type = string
}

variable "storage_network_id" {
  type = string
}

variable "provider_bridge" {
  type    = string
  default = "br0"
}

variable "ssh_public_key" {
  type      = string
  sensitive = true
}

variable "domain" {
  type    = string
  default = "homelab.local"
}

variable "mgmt_gateway" {
  type    = string
  default = "192.168.122.1"
}

variable "dns_servers" {
  type    = list(string)
  default = ["1.1.1.1", "8.8.8.8"]
}
