variable "nodes" {
  type = map(object({
    role        = string
    vcpu        = number
    memory      = number
    mgmt_ip     = string
    provider_ip = string
    storage_ip  = string

    osd_disk_count = optional(number, 0)
    osd_disk_size  = optional(number, 107374182400)
    os_disk_size   = optional(number, 53687091200)
  }))
}

variable "output_dir" {
  description = <<-EOT
      - ansible/inventory/   =>   hosts.ini
      - ansible/kolla/       =>   globals.yml
      - ansible/cephadm/     =>   cephadm inventory + service specs
  EOT
  type        = string
}

variable "vip_address" {
  type    = string
  default = "192.168.122.100"
}

variable "openstack_release" {
  type    = string
  default = "2025.1"
}

variable "ceph_release" {
  type    = string
  default = "reef"
}

variable "ceph_public_network" {
  type    = string
  default = "10.0.1.0/24"
}

variable "ceph_cluster_network" {
  type    = string
  default = "10.0.1.0/24"
}

variable "mgmt_interface" {
  type    = string
  default = "ens3"
}

variable "provider_interface" {
  type    = string
  default = "ens4"
}

variable "storage_interface" {
  type    = string
  default = "ens5"
}

variable "ssh_user" {
  type    = string
  default = "ansible"
}

variable "ssh_private_key_path" {
  type    = string
  default = "~/.ssh/homelab"
}

variable "domain" {
  type    = string
  default = "homelab.local"
}
