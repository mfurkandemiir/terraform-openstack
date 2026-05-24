terraform {
  required_providers {
    libvirt = {
      source  = "dmacvicar/libvirt"
      version = "~> 0.7.1"
    }
  }
}

resource "libvirt_pool" "homelab" {
  name = var.pool_name
  type = "dir"
  target {
    path = var.pool_path
  }
}

resource "libvirt_volume" "base_image" {
  name   = "ubuntu-24.04-base.qcow2"
  pool   = libvirt_pool.homelab.name
  source = var.base_image_path
  format = "qcow2"
}

resource "libvirt_volume" "os_disk" {
  for_each = var.nodes

  name           = "${each.key}-os.qcow2"
  pool           = libvirt_pool.homelab.name
  base_volume_id = libvirt_volume.base_image.id
  size           = each.value.os_disk_size
  format         = "qcow2"
}

locals {
  osd_disks_flat = flatten([
    for node_name, node_data in var.nodes : [
      for i in range(node_data.osd_disk_count) : {
        node_name = node_name
        index     = i
        size      = node_data.osd_disk_size
      }
    ]
  ])

  osd_disks = {
    for disk in local.osd_disks_flat : "${disk.node_name}-osd-${disk.index}" => disk
  }
}

resource "libvirt_volume" "osd_disk" {
  for_each = local.osd_disks

  name   = "${each.value.node_name}-osd-${each.value.index}.raw"
  pool   = libvirt_pool.homelab.name
  size   = each.value.size
  format = "raw"
}
