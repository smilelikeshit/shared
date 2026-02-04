## How This Architecture Is Implemented (Practical Mapping)

This repo implements the architecture in a “Terragrunt orchestrates Terraform modules” style, and GitHub Actions is the automation entrypoint.

### 1) GitHub Actions (the trigger + runner)
- Workflows in `.github/workflows/` run Terragrunt commands on pushes/PRs/tags/manual runs.
- Conceptually:
  - **Validate**: checks every Terragrunt stack (syntax + module wiring)
  - **Plan**: shows proposed changes for a specific project/environment
  - **Apply**: deploys the selected stacks to the target cloud

### 2) Root Terragrunt config (shared defaults for everything)
- `iac/terragrunt.hcl` is the “base layer” included by every environment stack.
- It typically defines shared behavior like:
  - remote state settings (where state lives, locking, encryption)
  - common provider configuration
  - shared inputs/tags that all stacks should inherit

### 3) Shared config values (single source of truth)
- `iac/common/region.yaml` (and similar files) hold reusable values.
- Each stack can read these so region/project/env values don’t get duplicated.

### 4) Module registry (central place to reference modules)
- `iac/modules.hcl` centralizes module “source” locations (paths/versions).
- Environment stacks reference modules via this registry so changing a module path/version is done once.

### 5) Project layer (project-specific locals)
- Each project has its own folder under `iac/project/<project_name>/`.
- `iac/project/<project_name>/terragrunt.hcl` defines project-wide locals/inputs (example: project_id, naming conventions, default labels).
- Environment stacks under that project include this file so they inherit project settings.

### 6) Environment stacks (the deployable units)
- Each deployable component (VPC, compute instance, etc.) has its own folder and `terragrunt.hcl`, e.g.:
  - `iac/project/project_alpha/prod/vpc/terragrunt.hcl`
  - `iac/project/project_alpha/stg/compute-instance/terragrunt.hcl`
- These stack configs:
  - include the root + project configs
  - select the Terraform module to use (from `modules/terraform/...`)
  - set environment-specific inputs (CIDRs, machine types, counts, etc.)

### 7) Terraform modules (reusable building blocks)
- `modules/terraform/...` contains the actual Terraform resources.
- Terragrunt stacks “wire up” modules by passing inputs and controlling where state is stored.

### End-to-end workflow (mental model)
1. You edit a module or a stack config
2. GitHub Actions (or you locally) runs `terragrunt run-all validate`
3. For a specific stack, you run `terragrunt plan`
4. If the plan looks good, you run `terragrunt apply`
5. Remote state is updated, and the infrastructure matches the declared configuration# Shared Infrastructure as Code (IaC)

This repository contains shared Terraform modules and Terragrunt configurations for managing infrastructure across multiple projects and environments.

## Directory Structure

```
shared/
├── .github/
│   ├── workflows/
│   │   ├── terragrunt-deploy.yml    # GitHub Actions workflow for deployments
│   │   ├── helmfile-deploy.yml      # GitHub Actions workflow for Helmfile deployments
│   │   └── README.md                # Workflow documentation
│   └── SECRETS.md                   # Secrets configuration guide
├── iac/                             # Terragrunt configurations
│   ├── terragrunt.hcl               # Root Terragrunt configuration
│   ├── modules.hcl                  # Module registry
│   ├── common/
│   │   └── region.yaml              # Shared region configuration
│   └── project/
│       ├── project_alpha/           # Project Alpha configurations
│       │   ├── terragrunt.hcl       # Project-level locals
│       │   ├── prod/
│       │   │   └── vpc/
│       │   │       └── terragrunt.hcl
│       │   └── stg/
│       │       └── compute-instance/
│       │           └── terragrunt.hcl
│       └── project_beta/            # Project Beta configurations
│           ├── prod/
│           └── stg/
│               └── terragrunt.hcl
├── modules/                         # Reusable Terraform modules
│   └── terraform/
│       ├── aws/
│       │   ├── ec2/
│       │   │   ├── main.tf
│       │   │   └── readme.md
│       │   └── vpc/
│       │       ├── main.tf
│       │       └── readme.md
│       ├── gcp/
│       │   ├── compute-instance/
│       │   │   ├── main.tf
│       │   │   └── readme.md
│       │   └── vpc/
│       │       ├── main.tf
│       │       └── readme.md
│       └── misc/
│           ├── rabbitmq/
│           └── vault/
└── release/
    └── cluster_name/
```
