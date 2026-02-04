# GitHub Actions Workflows

This directory contains GitHub Actions workflows for automated infrastructure deployment using Terragrunt.

## Workflows

### Terragrunt Deploy Workflow

**File**: [`terragrunt-deploy.yml`](.github/workflows/terragrunt-deploy.yml)

Automates the deployment of infrastructure changes across multiple projects and environments.

## Triggering the Workflow

### 1. Automatic Triggers

The workflow automatically triggers on:

| Event | Condition |
|-------|-----------|
| Push to `main` or `develop` | Changes in `iac/**`, `modules/terraform/**`, or workflow file |
| Pull Request | Changes in `iac/**`, `modules/terraform/**`, or workflow file |
| Tag Release | Tags matching `v*` (e.g., `v1.0.0`, `v2.1.3`) |

### 2. Manual Trigger (Workflow Dispatch)

You can manually trigger the workflow from the GitHub Actions tab:

1. Go to **Actions** → **Terragrunt Deploy**
2. Click **Run workflow**
3. Select the following parameters:
   - **Project**: `project_alpha`, `project_beta`, or `all`
   - **Environment**: `prod`, `stg`, or `all`
   - **Action**: `apply`, `plan`, or `validate`

## Workflow Jobs

### 1. Detect Changes

Identifies which projects and modules have changed using path filters.

**Outputs**:
- `project_alpha`: `true` if `iac/project/project_alpha/**` changed
- `project_beta`: `true` if `iac/project/project_beta/**` changed
- `modules_changed`: `true` if `modules/terraform/**` changed

### 2. Validate

Validates all Terraform/Terragrunt configurations before deployment.

**Runs when**: Any project or module has changed.

### 3. Plan

Creates execution plans for each project and environment.

**Runs when**: Changes detected in project or modules.

**Jobs**:
- `plan-project-alpha`: Plans for project_alpha (prod & stg)
- `plan-project-beta`: Plans for project_beta (prod & stg)

### 4. Apply

Applies infrastructure changes based on plans.

**Runs when**:
- Push event (not PR) AND changes detected
- Workflow dispatch event

**Jobs**:
- `apply-project-alpha`: Applies for project_alpha (prod & stg)
- `apply-project-beta`: Applies for project_beta (prod & stg)

### 5. Manual Deploy

Handles workflow dispatch events with custom parameters.

**Runs when**: `workflow_dispatch` event triggered.

### 6. Release

Creates a GitHub release when a tag is pushed.

**Runs when**: Tag matching `v*` is pushed.

### 7. Notify

Sends Slack notifications on workflow completion.

**Runs when**: Always (success or failure).

## Required Secrets

Configure the following secrets in your GitHub repository settings (`Settings` → `Secrets and variables` → `Actions`):

| Secret | Description | Example |
|--------|-------------|---------|
| `AWS_ACCESS_KEY_ID` | AWS access key for authentication | `AKIAIOSFODNN7EXAMPLE` |
| `AWS_SECRET_ACCESS_KEY` | AWS secret access key | `wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY` |
| `GCP_CREDENTIALS` | GCP service account credentials (JSON) | `{"type": "service_account", ...}` |
| `SLACK_WEBHOOK_URL` | (Optional) Slack webhook for notifications | `https://hooks.slack.com/services/...` |

## Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `TERRAGRUNT_VERSION` | `0.54.0` | Terragrunt version to use |
| `TERRAFORM_VERSION` | `1.5.7` | Terraform version to use |
| `AWS_REGION` | `us-east-1` | Default AWS region |

## Path Filters

The workflow only runs when changes are detected in specific paths:

```yaml
paths:
  - 'iac/**'                    # All IaC configurations
  - 'modules/terraform/**'       # All Terraform modules
  - '.github/workflows/terragrunt-deploy.yml'  # Workflow file itself
```

This prevents unnecessary runs when only documentation or unrelated files change.

## Environments

The workflow uses GitHub Environments for deployment protection:

| Environment | Description | Protection Rules |
|-------------|-------------|------------------|
| `project-alpha-prod` | Project Alpha Production | Requires approval |
| `project-alpha-stg` | Project Alpha Staging | No approval required |
| `project-beta-prod` | Project Beta Production | Requires approval |
| `project-beta-stg` | Project Beta Staging | No approval required |

To configure protection rules:
1. Go to **Settings** → **Environments**
2. Select an environment
3. Click **Add protection rule**

## Release Process

### Creating a Release

1. Tag your commit:
   ```bash
   git tag -a v1.0.0 -m "Release version 1.0.0"
   git push origin v1.0.0
   ```

2. The workflow will:
   - Deploy all changes to all environments
   - Generate release notes from commit messages
   - Create a GitHub release with the tag

### Release Notes Format

Release notes are automatically generated from commit messages between tags:

```markdown
## Release v1.0.0

### Changes in this release
- Add new VPC module for GCP
- Update Terraform version to 1.5.7
- Fix security group rules
```

## Best Practices

### 1. Branch Strategy

- **main**: Production-ready code
- **develop**: Staging/development code
- **feature/***: Feature branches

### 2. Pull Request Workflow

1. Create a feature branch
2. Make your changes
3. Open a pull request to `develop`
4. Review the plan output in the PR
5. Merge after approval

### 3. Production Deployment

1. Merge `develop` to `main`
2. The workflow automatically deploys to production
3. Monitor the workflow run

### 4. Rollback Procedure

If a deployment fails:

1. Revert the commit that caused the issue
2. Push the revert to the appropriate branch
3. The workflow will automatically deploy the revert

## Troubleshooting

### Workflow Not Triggering

**Problem**: Workflow doesn't run after pushing changes.

**Solutions**:
- Ensure changes are in the filtered paths (`iac/**`, `modules/terraform/**`)
- Check that the branch is `main` or `develop`
- Verify the workflow file is in `.github/workflows/`

### Authentication Errors

**Problem**: AWS/GCP authentication fails.

**Solutions**:
- Verify secrets are correctly configured
- Check that credentials have appropriate permissions
- Ensure credentials are not expired

### Plan Fails

**Problem**: `terragrunt plan` fails with errors.

**Solutions**:
- Review the workflow logs for detailed error messages
- Run `terragrunt validate` locally to catch syntax errors
- Check that all required variables are defined

### Apply Fails

**Problem**: `terragrunt apply` fails after successful plan.

**Solutions**:
- Resources may have been modified outside of Terraform
- Run `terragrunt plan -refresh-only` to see what changed
- Consider using `terragrunt import` for existing resources

## Local Development

### Running Locally

Before pushing, test your changes locally:

```bash
# Validate
cd iac
terragrunt run-all validate

# Plan
cd iac/project/project_alpha/prod
terragrunt plan

# Apply (careful!)
terragrunt apply
```

### Using Docker

If you don't have Terraform/Terragrunt installed:

```bash
# Run Terragrunt in Docker
docker run --rm -v $(pwd):/workdir -w /workdir \
  ghcr.io/gruntwork-io/terragrunt:latest \
  terragrunt plan
```

## Monitoring

### Workflow Status

Monitor workflow runs at:
`https://github.com/YOUR_ORG/YOUR_REPO/actions/workflows/terragrunt-deploy.yml`

### Slack Notifications

Configure `SLACK_WEBHOOK_URL` secret to receive notifications:
- Workflow started
- Workflow completed (success/failure)
- Deployment status per environment

## Security Considerations

1. **Secrets Management**: Never commit secrets to the repository
2. **Access Control**: Use GitHub Environments for approval workflows
3. **State Locking**: DynamoDB table prevents concurrent modifications
4. **State Encryption**: S3 backend encryption is enabled
5. **Least Privilege**: Use IAM roles with minimal required permissions

## Additional Resources

- [Terragrunt Documentation](https://terragrunt.gruntwork.io/)
- [Terraform Documentation](https://www.terraform.io/docs)
- [GitHub Actions Documentation](https://docs.github.com/en/actions)
- [AWS Provider Documentation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [Google Provider Documentation](https://registry.terraform.io/providers/hashicorp/google/latest/docs)
