output "mgmt_network_id" {
  value = libvirt_network.mgmt.id
}

output "mgmt_network_name" {
  value = libvirt_network.mgmt.name
}

output "storage_network_id" {
  value = libvirt_network.storage.id
}

output "storage_network_name" {
  value = libvirt_network.storage.name
}
