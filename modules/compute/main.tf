terraform {
  required_providers {
    libvirt = {
      source = "dmacvicar/libvirt"
    }
  }
}

resource "libvirt_cloudinit_disk" "node" {
  for_each = var.nodes
  name     = "${each.key}-cloudinit.iso"
  pool     = var.pool_name

  user_data = templatefile("${path.module}/templates/cloud_init_user_data.yaml", {
    hostname       = each.key
    domain         = var.domain
    ssh_public_key = var.ssh_public_key
    role           = each.value.role
  })

  network_config = templatefile("${path.module}/templates/cloud_init_network_config.yaml", {
    mgmt_ip      = each.value.mgmt_ip
    mgmt_gateway = var.mgmt_gateway
    provider_ip  = each.value.provider_ip
    storage_ip   = each.value.storage_ip
    dns_servers  = var.dns_servers
  })
}

resource "libvirt_domain" "node" {
  for_each  = var.nodes
  name      = each.key
  memory    = each.value.memory
  vcpu      = each.value.vcpu
  autostart = true

  cpu {
    mode = "host-passthrough"
  }

  machine    = "pc-q35"
  cloudinit  = libvirt_cloudinit_disk.node[each.key].id
  qemu_agent = true

  disk {
    volume_id = var.os_volume_ids[each.key]
  }

  dynamic "disk" {
    for_each = lookup(var.osd_volume_ids, each.key, [])
    content {
      volume_id = disk.value
    }
  }

  network_interface {
    network_id     = var.mgmt_network_id
    wait_for_lease = false
  }

  network_interface {
    bridge = var.provider_bridge
  }

  network_interface {
    network_id = var.storage_network_id
  }

  console {
    type        = "pty"
    target_port = "0"
    target_type = "serial"
  }

  graphics {
    type        = "spice"
    listen_type = "address"
    autoport    = true
  }
}
