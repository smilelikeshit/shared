# prod/vpc/terragrunt.hcl - HAS include
include "root" {
    path = find_in_parent_folders()
}

# stg/compute-instance/terragrunt.hcl - NO include
terraform {
    source = "../../../../../modules/terraform/${local.cloud_provider}/compute-instance"
}

inputs = {
    project_id   = "my-gcp-project"
    region       = local.region  # Use inherited value
    network_cidr = "10.0.0.0/24"
}

