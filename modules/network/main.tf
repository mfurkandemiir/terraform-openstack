terraform {
  required_providers {
    libvirt = {
      source  = "dmacvicar/libvirt"
      version = "~> 0.7.1"
    }
  }
}

resource "libvirt_network" "mgmt" {
  name      = "mgmt-net"
  mode      = "nat"
  domain    = var.mgmt_domain
  addresses = [var.mgmt_cidr]
  autostart = true

  dhcp {
    enabled = false
  }

  dns {
    enabled    = true
    local_only = false

    dynamic "forwarders" {
      for_each = var.dns_forwarders
      content {
        address = forwarders.value
      }
    }
  }
}

resource "libvirt_network" "storage" {
  name      = "storage-net"
  mode      = "none"
  domain    = var.storage_domain
  addresses = [var.storage_cidr]
  autostart = true

  dhcp {
    enabled = false
  }

  dns {
    enabled = false
  }

  xml {
    xslt = <<EOF
<?xml version="1.0" ?>
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
  <xsl:output omit-xml-declaration="yes" indent="yes"/>
  <xsl:template match="node()|@*">
    <xsl:copy>
      <xsl:apply-templates select="node()|@*"/>
    </xsl:copy>
  </xsl:template>
  <xsl:template match="/network">
    <network>
      <xsl:apply-templates select="node()|@*"/>
      <mtu size="9000"/>
    </network>
  </xsl:template>
</xsl:stylesheet>
EOF
  }
}
