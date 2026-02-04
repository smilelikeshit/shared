# GCP VPC Terraform Module

This module creates a VPC network and subnet in Google Cloud Platform.

## Resources Created

- `google_compute_network` - VPC network with auto-create subnetworks disabled
- `google_compute_subnetwork` - Subnet with specified CIDR range

## Usage

```hcl
module "vpc" {
    source     = "./modules/terraform/gcp/vpc"
    project_id = "my-gcp-project"
    region     = "us-central1"
}
```

## Variables

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| project_id | GCP Project ID | string | n/a | yes |
| region | GCP Region | string | us-central1 | no |

## Outputs

Currently, this module does not define any outputs.

## Requirements

- Terraform >= 0.12
- Google Cloud Provider

## Configuration

The module creates:
- VPC named `example-vpc`
- Subnet named `example-subnet` with CIDR `10.0.0.0/24`