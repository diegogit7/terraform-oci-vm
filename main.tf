terraform {
  required_providers {
    oci = { source = "oracle/oci", version = "~> 6.0" }
  }
}

provider "oci" { region = "sa-santiago-1" }

variable "ssh_public_key" {}


variable "tenancy_ocid" {
  default = "ocid1.tenancy.oc1..aaaaaaaatcts2pqzetvhbalpu3aahet4xdjyaoe5san2qzx5pbg364epw6la"
}

data "oci_identity_availability_domains" "ads" {
  compartment_id = var.tenancy_ocid
}

data "oci_core_images" "ubuntu" {
  compartment_id           = var.tenancy_ocid
  operating_system         = "Oracle Linux"
  shape                    = "VM.Standard.E2.1.Micro"
}

resource "oci_core_vcn" "vcn" {
  compartment_id = var.tenancy_ocid
  cidr_block     = "10.0.0.0/16"
  display_name   = "vcn"
}

resource "oci_core_subnet" "subnet" {
  compartment_id    = var.tenancy_ocid
  vcn_id            = oci_core_vcn.vcn.id
  cidr_block        = "10.0.0.0/24"
  display_name      = "subnet"
  security_list_ids = [oci_core_security_list.security_list.id]
}

resource "oci_core_security_list" "security_list" {
  compartment_id = var.tenancy_ocid
  vcn_id         = oci_core_vcn.vcn.id
  display_name   = "security_list"

  ingress_security_rules {
    protocol = "6"
    source   = "0.0.0.0/0"
    tcp_options {
      min = 22
      max = 22
    }
  }

  ingress_security_rules {
    protocol = "6"
    source   = "0.0.0.0/0"
    tcp_options {
      min = 80
      max = 80
    }
  }

  egress_security_rules {
    protocol    = "all"
    destination = "0.0.0.0/0"
  }
}

resource "oci_core_instance" "instance" {
  availability_domain = data.oci_identity_availability_domains.ads.availability_domains[0].name
  compartment_id      = var.tenancy_ocid
  shape               = "VM.Standard.E2.1.Micro"

  source_details {
    source_type = "image"
    source_id   = data.oci_core_images.ubuntu.images[0].id
  }

  create_vnic_details {
    assign_public_ip = true
    subnet_id        = oci_core_subnet.subnet.id
  }

  metadata = {
    ssh_authorized_keys = var.ssh_public_key
    user_data = base64encode(<<-EOF
      #!/bin/bash
      curl -fsSL https://get.docker.com | sh
      docker run -d -p 80:80 ghcr.io/diegogit7/proyecto-devops-kubernetes/mi-web:v1
    EOF
    )
  }
}
