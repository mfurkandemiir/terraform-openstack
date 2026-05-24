output "node_ips" {
  value = {
    for k, v in var.nodes : k => {
      management = v.mgmt_ip
      provider   = v.provider_ip
      storage    = v.storage_ip
    }
  }
}

output "ssh_commands" {
  value = {
    for k, v in var.nodes : k => "ssh -o StrictHostKeyChecking=no -i ${replace(var.ssh_public_key_path, ".pub", "")} ansible@${v.mgmt_ip}"
  }
}

output "vip_address" {
  value = var.vip_address
}

output "inventory_path" {
  value = module.inventory.inventory_path
}

output "deployment_instructions" {
  value = <<EOT
  all done!
  go forward:
  1. check all vms are up:
   %{for k, v in var.nodes}ssh -o StrictHostKeyChecking=no -i ${replace(var.ssh_public_key_path, ".pub", "")} ansible@${v.mgmt_ip} "echo OK"
   %{endfor}
  2. deploy ceph: /bin/bash scripts/deploy_ceph.sh
  3. deploy openstack: /bin/bash scripts/deploy_openstack.sh
  4. post deploy instructions: /bin/bash scripts/post_deploy.sh
EOT
}
