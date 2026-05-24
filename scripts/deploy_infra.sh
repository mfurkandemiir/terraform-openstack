#!/usr/bin/env bash
set -euo pipefail

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

if ! command -v terraform &>/dev/null; then
    echo -e "${RED}install terraform >= 1.5.0${NC}"
    exit 1
fi

if [ ! -f "terraform.tfvars" ]; then
    echo -e "${YELLOW}terraform.tfvars not found${NC}"
    cp terraform.tfvars.example terraform.tfvars
    echo -e "${YELLOW}review terraform.tfvars${NC}"
    exit 0
fi

echo "initializing"
terraform init

echo "planning"
terraform plan -out=tfplan

echo -e "${YELLOW}applying${NC}"
sleep 10
terraform apply "tfplan"

echo -e "${GREEN}all done${NC}"

INVENTORY_PATH=$(terraform output -raw inventory_path)
echo -e "inventory: ${YELLOW}$INVENTORY_PATH${NC}"

echo "healthcheck"
for ip in $(terraform output -json node_ips | jq -r '.[].management'); do
    while ! ssh -o StrictHostKeyChecking=no -o ConnectTimeout=5 ansible@$ip "echo OK" &>/dev/null; do
        echo -n "."
        sleep 5
    done
    echo " $ip is reachable."
done
echo -e "${GREEN}all green${NC}"
