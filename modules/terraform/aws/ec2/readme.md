# AWS EC2 Terraform Module

This module creates an EC2 instance on AWS.

## Usage

```hcl
module "ec2_instance" {
    source = "./modules/terraform/aws/ec2"
}
```

## Resources Created

- `aws_instance.example` - EC2 instance running Amazon Linux 2

## Configuration

The module creates a single EC2 instance with the following default configuration:

- **AMI**: `ami-0c55b159cbfafe1f0` (Amazon Linux 2 - update based on your region)
- **Instance Type**: `t2.micro`
- **Tags**: `Name = "example-instance"`

## Outputs

| Name | Description |
|------|-------------|
| `instance_id` | The ID of the EC2 instance |
| `public_ip` | The public IP address of the EC2 instance |

## Requirements

- Terraform >= 0.12
- AWS Provider

## Notes

- Update the AMI ID based on your target AWS region
- Ensure you have appropriate AWS credentials configured
- Default instance type is `t2.micro` (free tier eligible)