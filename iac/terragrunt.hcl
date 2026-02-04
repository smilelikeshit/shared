# Terragrunt configuration file

# Configure Terragrunt to automatically store tfstate files in S3
remote_state {
    backend = "s3"
    
    config = {
        bucket         = "my-terraform-state-bucket"
        key            = "${path_relative_to_include()}/terraform.tfstate"
        region         = "us-east-1"
        encrypt        = true
        dynamodb_table = "terraform-locks"
    }
    
    generate = {
        path      = "backend.tf"
        if_exists = "overwrite_terragrunt"
    }
}

# Generate provider configuration
generate "provider" {
    path      = "provider.tf"
    if_exists = "overwrite_terragrunt"
    
    contents = <<EOF
terraform {
    required_version = ">= 1.0"
    
    required_providers {
        aws = {
            source  = "hashicorp/aws"
            version = "~> 5.0"
        }
        google = {
            source  = "hashicorp/google"
            version = "~> 5.0"
        }
    }
}

provider "aws" {
    region = var.aws_region
}

provider "google" {
    project = var.gcp_project_id
    region  = var.gcp_region
}
EOF
}

# Define inputs that will be passed to the Terraform module
inputs = {
    aws_region             = "us-east-1"
    gcp_project_id         = "your-project-id"
    gcp_region             = "us-central1"
    environment            = "dev"
    project                = "my-project"
}

# Configure retry settings
retryable_errors = [
    "(?s).*Error installing provider.*tcp.*connection reset by peer.*",
    "(?s).*ssh_exchange_identification.*Connection closed by remote host.*",
]

retry_max_attempts       = 3
retry_sleep_interval_sec = 5