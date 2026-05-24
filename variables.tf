variable "libvirt_uri" {
  type    = string
  default = "qemu:///system"
}

variable "ssh_public_key_path" {
  type    = string
  default = "~/.ssh/homelab.pub"
}

variable "base_image_path" {
  type = string
}

variable "provider_bridge" {
  type    = string
  default = "br0"
}

variable "mgmt_cidr" {
  type    = string
  default = "192.168.122.0/24"
}

variable "storage_cidr" {
  type    = string
  default = "10.0.1.0/24"
}

variable "mgmt_gateway" {
  type    = string
  default = "192.168.122.1"
}

variable "vip_address" {
  type    = string
  default = "192.168.122.100"
}

variable "domain" {
  type    = string
  default = "homelab.local"
}

variable "nodes" {
  type = map(object({
    role           = string
    vcpu           = number
    memory         = number
    mgmt_ip        = string
    provider_ip    = string
    storage_ip     = string
    osd_disk_count = optional(number, 0)
    os_disk_size   = optional(number, 53687091200)
    osd_disk_size  = optional(number, 107374182400)
  }))
  default = {
    "controller-1" = {
      role           = "controller"
      vcpu           = 4
      memory         = 16384
      mgmt_ip        = "192.168.122.11"
      provider_ip    = "10.0.0.11"
      storage_ip     = "10.0.1.11"
      osd_disk_count = 3
    }
    "controller-2" = {
      role           = "controller"
      vcpu           = 4
      memory         = 16384
      mgmt_ip        = "192.168.122.12"
      provider_ip    = "10.0.0.12"
      storage_ip     = "10.0.1.12"
      osd_disk_count = 3
    }
    "controller-3" = {
      role           = "controller"
      vcpu           = 4
      memory         = 16384
      mgmt_ip        = "192.168.122.13"
      provider_ip    = "10.0.0.13"
      storage_ip     = "10.0.1.13"
      osd_disk_count = 3
    }
    "compute-1" = {
      role           = "compute"
      vcpu           = 8
      memory         = 32768
      mgmt_ip        = "192.168.122.21"
      provider_ip    = "10.0.0.21"
      storage_ip     = "10.0.1.21"
      osd_disk_count = 3
    }
    "compute-2" = {
      role           = "compute"
      vcpu           = 8
      memory         = 32768
      mgmt_ip        = "192.168.122.22"
      provider_ip    = "10.0.0.22"
      storage_ip     = "10.0.1.22"
      osd_disk_count = 3
    }
  }
}
