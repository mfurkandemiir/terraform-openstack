module "network" {
  source       = "./modules/network"
  mgmt_cidr    = var.mgmt_cidr
  storage_cidr = var.storage_cidr
}

module "storage" {
  source          = "./modules/storage"
  base_image_path = var.base_image_path
  nodes           = var.nodes
}

module "compute" {
  source             = "./modules/compute"
  nodes              = var.nodes
  pool_name          = module.storage.pool_name
  os_volume_ids      = module.storage.os_volume_ids
  osd_volume_ids     = module.storage.osd_volume_ids
  mgmt_network_id    = module.network.mgmt_network_id
  storage_network_id = module.network.storage_network_id
  provider_bridge    = var.provider_bridge
  ssh_public_key     = file(var.ssh_public_key_path)
  domain             = var.domain
  mgmt_gateway       = var.mgmt_gateway
}

module "inventory" {
  source      = "./modules/inventory"
  nodes       = var.nodes
  output_dir  = "${path.module}/ansible"
  vip_address = var.vip_address
}
