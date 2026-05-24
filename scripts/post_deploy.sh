#!/usr/bin/env bash
set -euo pipefail

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${YELLOW}Running Post-Deployment Tasks${NC}"

if [ ! -f "/etc/kolla/admin-openrc.sh" ]; then
    echo "admin-openrc.sh not found. Did you run script 03?"
    exit 1
fi

source /etc/kolla/admin-openrc.sh

echo "creating provider network"
openstack network create --external --provider-physical-network physnet1 --provider-network-type flat public
openstack subnet create --network public --allocation-pool start=10.0.0.100,end=10.0.0.200 --dns-nameserver 8.8.8.8 --gateway 10.0.0.1 --subnet-range 10.0.0.0/24 public-subnet

echo "creating flavors"
openstack flavor create --id 1 --ram 512 --disk 1 --vcpus 1 m1.tiny
openstack flavor create --id 2 --ram 2048 --disk 20 --vcpus 1 m1.small
openstack flavor create --id 3 --ram 4096 --disk 40 --vcpus 2 m1.medium
openstack flavor create --id 4 --ram 8192 --disk 80 --vcpus 4 m1.large

echo "pulling cirros image"
wget -q https://download.cirros-cloud.net/0.6.2/cirros-0.6.2-x86_64-disk.img
openstack image create "cirros" --file cirros-0.6.2-x86_64-disk.img --disk-format qcow2 --container-format bare --public

echo "creating demo project"
openstack project create --domain default --description "Demo Project" demo
openstack user create --domain default --password demo demo
openstack role add --project demo --user demo _member_

echo "creating demo network"
openstack network create --project demo internal
openstack subnet create --project demo --network internal --subnet-range 172.16.0.0/24 --gateway 172.16.0.1 --dns-nameserver 8.8.8.8 internal-subnet
openstack router create --project demo demo-router
openstack router add subnet demo-router internal-subnet
openstack router set --external-gateway public demo-router

echo "configuring security groups"
DEMO_PROJECT_ID=$(openstack project show demo -f value -c id)
SEC_GROUP_ID=$(openstack security group list --project demo -f value -c ID | head -n 1)
openstack security group rule create --protocol icmp $SEC_GROUP_ID
openstack security group rule create --protocol tcp --dst-port 22 $SEC_GROUP_ID
openstack security group rule create --protocol tcp --dst-port 80 $SEC_GROUP_ID
openstack security group rule create --protocol tcp --dst-port 443 $SEC_GROUP_ID

echo "registering radosgw to swift"
RGW_URL="http://$(terraform output -raw vip_address):7480/swift/v1/AUTH_%(project_id)s"
openstack service create --name swift --description "OpenStack Object Storage" object-store || true
openstack endpoint create --region RegionOne object-store public $RGW_URL || true
openstack endpoint create --region RegionOne object-store internal $RGW_URL || true
openstack endpoint create --region RegionOne object-store admin $RGW_URL || true

echo -e "${GREEN}all done${NC}"
