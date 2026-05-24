output "pool_name" {
  value = libvirt_pool.homelab.name
}

output "base_volume_id" {
  value = libvirt_volume.base_image.id
}

output "os_volume_ids" {
  value = { for k, v in libvirt_volume.os_disk : k => v.id }
}

locals {
  osd_volumes_grouped = {
    for node_name, node_data in var.nodes : node_name => [
      for i in range(node_data.osd_disk_count) : libvirt_volume.osd_disk["${node_name}-osd-${i}"].id
    ]
  }
}

output "osd_volume_ids" {
  value = local.osd_volumes_grouped
}
