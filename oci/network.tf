module "vcn" {
  source                       = "oracle-terraform-modules/vcn/oci"
  version                      = "4.0.0"
  compartment_id               = var.oci_compartment_ocid
  region                       = var.oci_region
  tenancy_id                   = var.oci_tenancy_ocid
  internet_gateway_route_rules = null
  local_peering_gateways       = null
  nat_gateway_route_rules      = null
  vcn_name                     = "OCI VCN"
  vcn_dns_label                = "ocivcn"
  vcn_cidrs                    = ["172.16.0.0/16"]
  create_internet_gateway      = true
  create_nat_gateway           = true
  create_service_gateway       = true
}

resource "oci_core_security_list" "public_subnet_sl" {
  compartment_id = var.oci_compartment_ocid
  vcn_id         = module.vcn.vcn_id
  display_name   = "Public Subnet Security List"

  egress_security_rules {
    stateless        = false
    destination      = "0.0.0.0/0"
    destination_type = "CIDR_BLOCK"
    protocol         = "all"
  }

  ingress_security_rules {
    stateless   = false
    source      = "172.16.0.0/16"
    source_type = "CIDR_BLOCK"
    protocol    = "all"
  }

  # ingress_security_rules {
  #   stateless   = false
  #   source      = "0.0.0.0/0"
  #   source_type = "CIDR_BLOCK"
  #   protocol    = "6"
  #   tcp_options {
  #     min = 22
  #     max = 22
  #   }
  # }

  ingress_security_rules {
    protocol    = "6"
    source      = "0.0.0.0/0"
    source_type = "CIDR_BLOCK"
    stateless   = false
    tcp_options {
      max = 80
      min = 80
    }
  }

  ingress_security_rules {
    protocol    = "6"
    source      = "0.0.0.0/0"
    source_type = "CIDR_BLOCK"
    stateless   = false
    tcp_options {
      max = 443
      min = 443
    }
  }

  ingress_security_rules {
    stateless   = false
    source      = "0.0.0.0/0"
    source_type = "CIDR_BLOCK"
    protocol    = "6"
    tcp_options {
      min = 2222
      max = 2222
    }
  }

  ingress_security_rules {
    stateless   = false
    source      = "0.0.0.0/0"
    source_type = "CIDR_BLOCK"
    protocol    = "6"
    tcp_options {
      min = 22222
      max = 22222
    }
  }

  ingress_security_rules {
    protocol    = "17"
    source      = "0.0.0.0/0"
    source_type = "CIDR_BLOCK"
    stateless   = false
    udp_options {
      min = 3478
      max = 3478
    }
  }

  # LiveKit TCP fallback (WebRTC over TCP)
  ingress_security_rules {
    stateless   = false
    source      = "0.0.0.0/0"
    source_type = "CIDR_BLOCK"
    protocol    = "6" # TCP
    tcp_options {
      min = 7881
      max = 7881
    }
  }

  # Tailnet relay (UDP)
  ingress_security_rules {
    stateless   = false
    source      = "0.0.0.0/0"
    source_type = "CIDR_BLOCK"
    protocol    = "17" # UDP
    udp_options {
      min = 8932
      max = 8932
    }
  }

  # LiveKit WebRTC media ports (UDP range)
  ingress_security_rules {
    stateless   = false
    source      = "0.0.0.0/0"
    source_type = "CIDR_BLOCK"
    protocol    = "17" # UDP
    udp_options {
      min = 50100
      max = 50200
    }
  }
}

resource "oci_core_subnet" "vcn_public_subnet" {
  compartment_id    = var.oci_compartment_ocid
  vcn_id            = module.vcn.vcn_id
  cidr_block        = "172.16.0.0/24"
  route_table_id    = module.vcn.ig_route_id
  security_list_ids = [
    oci_core_security_list.public_subnet_sl.id
  ]
  display_name      = "Public Subnet"
  dns_label         = "publicsubnet"
}
