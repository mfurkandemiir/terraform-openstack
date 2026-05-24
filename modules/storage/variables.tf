variable "pool_name" {
  type    = string
  default = "homelab"
}

variable "pool_path" {
  type    = string
  default = "/var/lib/libvirt/images/homelab"
}

variable "base_image_path" {
  type    = string
  default = "/var/lib/libvirt/images/ubuntu-24.04-server-cloudimg-amd64.img"
}

variable "nodes" {
  type = map(object({
    role           = string
    vcpu           = number
    memory         = number
    os_disk_size   = optional(number, 53687091200) # 50GB
    osd_disk_count = optional(number, 0)
    osd_disk_size  = optional(number, 107374182400) # 100GB
    mgmt_ip        = string
    provider_ip    = string
    storage_ip     = string
  }))
}
