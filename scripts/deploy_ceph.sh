#!/usr/bin/env bash
set -euo pipefail

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${YELLOW}deploying ceph${NC}"

CONTROLLER_1_IP=$(terraform output -json node_ips | jq -r '."controller-1".management')
CONTROLLER_1_STORAGE=$(terraform output -json node_ips | jq -r '."controller-1".storage')

echo -e "bootstrapping cephadm at ($CONTROLLER_1_IP)"

ssh -o StrictHostKeyChecking=no ansible@$CONTROLLER_1_IP <<'EOF'
sudo -i
if ! command -v cephadm &> /dev/null; then
    curl --silent --remote-name --location https://github.com/ceph/ceph/raw/reef/src/cephadm/cephadm
    chmod +x cephadm
    ./cephadm add-repo --release reef
    ./cephadm install
fi

mkdir -p /etc/ceph
cephadm bootstrap \
    --mon-ip '$CONTROLLER_1_STORAGE' \
    --cluster-network '10.0.1.0/24' \
    --initial-dashboard-password 'homelab-ceph' \
    --dashboard-password-noupdate \
    --allow-fqdn-hostname \
    --single-host-defaults=false

sleep 10
ceph -s
EOF

echo -e "copying ssh keys to all nodes"
ssh -o StrictHostKeyChecking=no ansible@$CONTROLLER_1_IP <<'EOF'
sudo cat /etc/ceph/ceph.pub
EOF

echo -e "configuring services"
scp -o StrictHostKeyChecking=no ansible/cephadm/service_specs.yml ansible@$CONTROLLER_1_IP:/tmp/
ssh -o StrictHostKeyChecking=no ansible@$CONTROLLER_1_IP <<'EOF'
sudo ceph orch apply -i /tmp/service_specs.yml
EOF

echo -e "creating pools"
ssh -o StrictHostKeyChecking=no ansible@$CONTROLLER_1_IP <<'EOF'
sudo ceph osd pool create images 32
sudo ceph osd pool create volumes 64
sudo ceph osd pool create vms 32
sudo ceph osd pool create backups 32

sudo ceph osd pool application enable images rbd
sudo ceph osd pool application enable volumes rbd
sudo ceph osd pool application enable vms rbd
sudo ceph osd pool application enable backups rbd
EOF

echo -e "creating cephx users"
ssh -o StrictHostKeyChecking=no ansible@$CONTROLLER_1_IP <<'EOF'
sudo ceph auth get-or-create client.glance mon 'profile rbd' osd 'profile rbd pool=images' mgr 'profile rbd pool=images' > /tmp/ceph.client.glance.keyring
sudo ceph auth get-or-create client.cinder mon 'profile rbd' osd 'profile rbd pool=volumes, profile rbd pool=vms, profile rbd pool=images' mgr 'profile rbd pool=volumes, profile rbd pool=vms, profile rbd pool=images' > /tmp/ceph.client.cinder.keyring
sudo ceph auth get-or-create client.nova mon 'profile rbd' osd 'profile rbd pool=vms' mgr 'profile rbd pool=vms' > /tmp/ceph.client.nova.keyring
sudo ceph auth get-or-create client.cinder-backup mon 'profile rbd' osd 'profile rbd pool=backups' mgr 'profile rbd pool=backups' > /tmp/ceph.client.cinder-backup.keyring
sudo cp /etc/ceph/ceph.conf /tmp/
sudo chown ansible:ansible /tmp/ceph.*
EOF

echo -e "fetching ceph configs"
mkdir -p ansible/kolla/config/{glance,cinder/cinder-volume,cinder/cinder-backup,nova}
scp -o StrictHostKeyChecking=no ansible@$CONTROLLER_1_IP:/tmp/ceph.conf ansible/kolla/config/
scp -o StrictHostKeyChecking=no ansible@$CONTROLLER_1_IP:/tmp/ceph.client.*.keyring ansible/kolla/config/

cp ansible/kolla/config/ceph.conf ansible/kolla/config/glance/
cp ansible/kolla/config/ceph.client.glance.keyring ansible/kolla/config/glance/

cp ansible/kolla/config/ceph.conf ansible/kolla/config/cinder/cinder-volume/
cp ansible/kolla/config/ceph.client.cinder.keyring ansible/kolla/config/cinder/cinder-volume/

cp ansible/kolla/config/ceph.conf ansible/kolla/config/cinder/cinder-backup/
cp ansible/kolla/config/ceph.client.cinder.keyring ansible/kolla/config/cinder/cinder-backup/
cp ansible/kolla/config/ceph.client.cinder-backup.keyring ansible/kolla/config/cinder/cinder-backup/

cp ansible/kolla/config/ceph.conf ansible/kolla/config/nova/
cp ansible/kolla/config/ceph.client.cinder.keyring ansible/kolla/config/nova/

echo -e "${GREEN}all done${NC}"
