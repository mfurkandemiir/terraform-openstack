#!/usr/bin/env bash
set -euo pipefail

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${YELLOW}pre deploy${NC}"

if [[ $EUID -ne 0 ]]; then
    echo -e "${RED}run as root${NC}"
    exit 1
fi

echo "installing deps"
apt-get update
apt-get install -y qemu-kvm libvirt-daemon-system virtinst bridge-utils virt-manager libguestfs-tools cloud-image-utils wget unzip

echo "running libvirtd"
systemctl enable --now libvirtd

if [ -n "${SUDO_USER:-}" ]; then
    usermod -aG libvirt "$SUDO_USER"
    usermod -aG kvm "$SUDO_USER"
fi

echo "creating storage pool dir: /var/lib/libvirt/images/homelab"
mkdir -p /var/lib/libvirt/images/homelab

echo "downloading the image"
IMAGE_PATH="/var/lib/libvirt/images/ubuntu-24.04-server-cloudimg-amd64.img"
if [ ! -f "$IMAGE_PATH" ]; then
    wget -q --show-progress "https://cloud-images.ubuntu.com/releases/24.04/release/ubuntu-24.04-server-cloudimg-amd64.img" -O "$IMAGE_PATH"
else
    echo -e "${GREEN}already exists: $IMAGE_PATH${NC}"
fi

echo "verifying"
if grep -E 'Y|1' /sys/module/kvm_intel/parameters/nested 2>/dev/null || grep -E 'Y|1' /sys/module/kvm_amd/parameters/nested 2>/dev/null; then
    echo -e "${GREEN}INFO: nested virtualization is ENABLED${NC}"
else
    echo -e "${YELLOW}WARN: nested virtualization is NOT ENABLED${NC}"
fi

PHYS_INT=${1:-""}
if [ -z "$PHYS_INT" ]; then
    echo -e "${YELLOW}no bridge network${NC}"
else
    echo "configuring bridge on $PHYS_INT..."
    cat <<EOF >/etc/netplan/01-netcfg.yaml
network:
  version: 2
  renderer: networkd
  ethernets:
    $PHYS_INT:
      dhcp4: false
  bridges:
    br0:
      interfaces: [$PHYS_INT]
      dhcp4: true
      parameters:
        stp: false
        forward-delay: 0
EOF
    echo -e "${YELLOW}configuration created at /etc/netplan/01-netcfg.yaml. apply with 'netplan apply'${NC}"
fi

echo -e "${GREEN}all done${NC}"
