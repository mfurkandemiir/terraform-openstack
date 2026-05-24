#!/usr/bin/env bash
set -euo pipefail

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${YELLOW}deploying openstack${NC}"

echo "creating venv"
python3 -m venv kolla-venv
source kolla-venv/bin/activate
pip install -U pip
pip install 'ansible>=8,<10'
pip install git+https://opendev.org/openstack/kolla-ansible@stable/2025.1
mkdir -p /etc/kolla
chown $USER:$USER /etc/kolla
cp -r kolla-venv/share/kolla-ansible/etc_examples/kolla/* /etc/kolla/
cp ansible/inventory/hosts.ini /etc/kolla/
cp ansible/kolla/globals.yml /etc/kolla/
if [ -d "ansible/kolla/config" ]; then
    cp -r ansible/kolla/config /etc/kolla/
fi

kolla-genpwd

echo -e "${YELLOW}bootstrapping${NC}"
kolla-ansible -i /etc/kolla/hosts.ini bootstrap-servers

echo -e "${YELLOW}checking${NC}"
kolla-ansible -i /etc/kolla/hosts.ini prechecks

echo -e "${YELLOW}deploying${NC}"
kolla-ansible -i /etc/kolla/hosts.ini deploy

echo -e "${YELLOW}generating admin-openrc.sh${NC}"
kolla-ansible -i /etc/kolla/hosts.ini post-deploy

source /etc/kolla/admin-openrc.sh
echo -e "${GREEN}all done${NC}"
echo -e "horizon login info: /etc/kolla/admin-openrc.sh"
