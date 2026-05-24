variable "mgmt_cidr" {
  type    = string
  default = "192.168.122.0/24"
}

variable "storage_cidr" {
  type    = string
  default = "10.0.1.0/24"
}

variable "mgmt_domain" {
  type    = string
  default = "mgmt.homelab.local"
}

variable "storage_domain" {
  type    = string
  default = "storage.homelab.local"
}

variable "dns_forwarders" {
  type    = list(string)
  default = ["1.1.1.1", "8.8.8.8"]
}
