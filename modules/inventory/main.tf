locals {
  controllers = {
    for name, node in var.nodes : name => node
    if node.role == "controller"
  }

  computes = {
    for name, node in var.nodes : name => node
    if node.role == "compute"
  }

  osd_nodes = {
    for name, node in var.nodes : name => node
    if node.osd_disk_count > 0
  }

  controller_names = sort(keys(local.controllers))
  compute_names    = sort(keys(local.computes))
  all_node_names   = sort(keys(var.nodes))
  osd_node_names   = sort(keys(local.osd_nodes))

  first_controller = local.controller_names[0]
}

resource "local_file" "ansible_inventory" {
  filename = "${var.output_dir}/ansible/inventory/hosts.ini"

  content = templatefile("${path.module}/templates/ansible_inventory.ini.tftpl", {
    nodes                = var.nodes
    controllers          = local.controllers
    computes             = local.computes
    controller_names     = local.controller_names
    compute_names        = local.compute_names
    all_node_names       = local.all_node_names
    first_controller     = local.first_controller
    ssh_user             = var.ssh_user
    ssh_private_key_path = var.ssh_private_key_path
  })

  file_permission      = "0640"
  directory_permission = "0750"
}

resource "local_file" "kolla_globals" {
  filename = "${var.output_dir}/ansible/kolla/globals.yml"

  content = templatefile("${path.module}/templates/kolla_globals.yml.tftpl", {
    openstack_release  = var.openstack_release
    vip_address        = var.vip_address
    mgmt_interface     = var.mgmt_interface
    provider_interface = var.provider_interface
    storage_interface  = var.storage_interface
  })

  file_permission      = "0640"
  directory_permission = "0750"
}

resource "local_file" "cephadm_hosts" {
  filename = "${var.output_dir}/ansible/cephadm/hosts.yml"

  content = templatefile("${path.module}/templates/cephadm_hosts.yml.tftpl", {
    nodes                = var.nodes
    first_controller     = local.first_controller
    all_node_names       = local.all_node_names
    ceph_release         = var.ceph_release
    ssh_user             = var.ssh_user
    ssh_private_key_path = var.ssh_private_key_path
  })

  file_permission      = "0640"
  directory_permission = "0750"
}

resource "local_file" "ceph_service_specs" {
  filename = "${var.output_dir}/ansible/cephadm/service_specs.yml"

  content = templatefile("${path.module}/templates/ceph_service_specs.yml.tftpl", {
    nodes                = var.nodes
    controllers          = local.controllers
    controller_names     = local.controller_names
    osd_nodes            = local.osd_nodes
    osd_node_names       = local.osd_node_names
    first_controller     = local.first_controller
    ceph_release         = var.ceph_release
    ceph_public_network  = var.ceph_public_network
    ceph_cluster_network = var.ceph_cluster_network
  })

  file_permission      = "0640"
  directory_permission = "0750"
}
