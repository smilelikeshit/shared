# GCP Compute Instance Terraform Module

This module creates a Google Compute Engine instance with configurable parameters.

## Usage

```hcl
module "compute_instance" {
    source = "./modules/terraform/gcp/compute-instance"
    
    project_id      = "my-gcp-project"
    disk_image      = "debian-cloud/debian-11"
    startup_script  = "echo 'Hello World' > /tmp/hello.txt"
}
```

## Variables

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| project_id | The GCP project ID | `string` | n/a | yes |
| disk_image | The disk image for the boot disk | `string` | `"debian-cloud/debian-11"` | no |
| startup_script | Startup script to run on instance creation | `string` | `"echo 'Hello World' > /tmp/hello.txt"` | no |

## Resources Created

- `google_compute_instance.default` - A compute instance in us-central1-a zone with:
    - Machine type: e2-medium
    - Network: default
    - Ephemeral public IP
    - Tags: web, dev

## Outputs

This module currently does not expose any outputs.
