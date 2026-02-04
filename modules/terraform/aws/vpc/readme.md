# AWS VPC Terraform Module

## Description

This Terraform module creates an AWS VPC (Virtual Private Cloud) with configurable networking components.

## Usage

```hcl
module "vpc" {
    source = "./modules/terraform/aws/vpc"

    vpc_cidr           = "10.0.0.0/16"
    vpc_name           = "my-vpc"
    enable_dns_support = true
    enable_dns_hostnames = true
    
    tags = {
        Environment = "production"
        Project     = "example"
    }
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| vpc_cidr | CIDR block for VPC | `string` | n/a | yes |
| vpc_name | Name of the VPC | `string` | n/a | yes |
| enable_dns_support | Enable DNS support in the VPC | `bool` | `true` | no |
| enable_dns_hostnames | Enable DNS hostnames in the VPC | `bool` | `true` | no |
| tags | Tags to apply to resources | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| vpc_id | The ID of the VPC |
| vpc_cidr_block | The CIDR block of the VPC |
| vpc_arn | The ARN of the VPC |

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| aws | >= 4.0 |
