output "inventory_path" {
  value = local_file.ansible_inventory.filename
}

output "kolla_globals_path" {
  value = local_file.kolla_globals.filename
}

output "cephadm_hosts_path" {
  value = local_file.cephadm_hosts.filename
}

output "ceph_service_specs_path" {
  value = local_file.ceph_service_specs.filename
}
