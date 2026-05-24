output "domain_ids" {
  value = {
    for name, domain in libvirt_domain.node : name => domain.id
  }
}

output "domain_names" {
  value = {
    for name, domain in libvirt_domain.node : name => domain.name
  }
}

output "nodes_config" {
  value = var.nodes
}
