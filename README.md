# Openstack Cloud Environment for Home Setups ![Architecture Badge](https://img.shields.io/badge/Architecture-OpenStack%20Epoxy%20%7C%20Ceph%20Reef%20%7C%20OVN-blue)

```mermaid
flowchart TB
    subgraph Physical Host [KVM Hypervisor / Host]

        subgraph Networks [Virtual Networks]
            M[Management 192.168.122.0/24<br/>NAT]
            P[Provider 10.0.0.0/24<br/>Linux Bridge]
            S[Storage 10.0.1.0/24<br/>Isolated, MTU 9000]
        end

        subgraph Controllers [Controller Nodes x3]
            direction TB
            C_API(HAProxy + Keepalived VIP<br/>OpenStack APIs)
            C_OVN(OVN Central, Galera DB, RabbitMQ)
            C_CEPH(Ceph MON, MGR, RadosGW)
        end

        subgraph Computes [Compute Nodes x2]
            direction TB
            COM_NOVA(Nova Compute<br/>Nested KVM)
            COM_OVN(OVN Controller)
            COM_CEPH(Ceph OSDs<br/>Raw Volumes)
        end

        M <==> Controllers
        M <==> Computes

        S <==> C_CEPH
        S <==> COM_CEPH

        P <==> C_API
        P <==> COM_OVN

    end

    classDef net fill:#e1f5fe,stroke:#0288d1,stroke-width:2px,color:#000;
    classDef ctrl fill:#e8f5e9,stroke:#2e7d32,stroke-width:2px,color:#000;
    classDef comp fill:#fff3e0,stroke:#ef6c00,stroke-width:2px,color:#000;

    class M,P,S net;
    class C_API,C_OVN,C_CEPH ctrl;
    class COM_NOVA,COM_OVN,COM_CEPH comp;
```

## Setup

- **Host**: Ubuntu 24.04
- **Hardware**: Minimum 28 vCPUs, 112GB RAM, 2TB Storage.
- **Networking**: `br0`

---

```bash
/bin/bash scripts/pre_deploy.sh
cp terraform.tfvars.example terraform.tfvars # dont forget to modify your variables
/bin/bash scripts/deploy_infra.sh
/bin/bash scripts/deploy_ceph.sh
/bin/bash scripts/deploy_openstack.sh
/bin/bash scripts/post_deploy.sh
```
