# GitHub Secrets Configuration Guide

This guide explains how to configure the required secrets for the Terragrunt Deploy workflow.

## Required Secrets

### AWS Credentials

#### AWS_ACCESS_KEY_ID

**Description**: AWS access key ID for authenticating with AWS services.

**How to generate**:

1. Sign in to the [AWS Management Console](https://console.aws.amazon.com/)
2. Navigate to **IAM** → **Users**
3. Select your user or create a new one
4. Go to **Security credentials** tab
5. Click **Create access key**
6. Copy the **Access key ID**

**Example**: `AKIAIOSFODNN7EXAMPLE`

#### AWS_SECRET_ACCESS_KEY

**Description**: AWS secret access key for authenticating with AWS services.

**How to generate**:

1. Follow the same steps as above for AWS_ACCESS_KEY_ID
2. Copy the **Secret access key** (only shown once!)

**Example**: `wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY`

**⚠️ Important**: Store this securely. You won't be able to retrieve it again.

### GCP Credentials

#### GCP_CREDENTIALS

**Description**: GCP service account credentials in JSON format.

**How to generate**:

1. Go to the [Google Cloud Console](https://console.cloud.google.com/)
2. Navigate to **IAM & Admin** → **Service Accounts**
3. Click **Create Service Account**
4. Enter a name (e.g., `github-actions-deployer`)
5. Click **Create and Continue**
6. Grant appropriate roles (see [Required Permissions](#required-permissions) below)
7. Click **Done**
8. Click on the newly created service account
9. Go to **Keys** tab
10. Click **Add Key** → **Create new key**
11. Select **JSON** format
12. Click **Create**
13. Download the JSON file
14. Open the JSON file and copy its entire content

**Example**:
```json
{
  "type": "service_account",
  "project_id": "your-project-id",
  "private_key_id": "key-id",
  "private_key": "-----BEGIN PRIVATE KEY-----\n...\n-----END PRIVATE KEY-----\n",
  "client_email": "github-actions@your-project-id.iam.gserviceaccount.com",
  "client_id": "client-id",
  "auth_uri": "https://accounts.google.com/o/oauth2/auth",
  "token_uri": "https://oauth2.googleapis.com/token",
  "auth_provider_x509_cert_url": "https://www.googleapis.com/oauth2/v1/certs",
  "client_x509_cert_url": "https://www.googleapis.com/robot/v1/metadata/x509/github-actions%40your-project-id.iam.gserviceaccount.com"
}
```

### Slack Webhook (Optional)

#### SLACK_WEBHOOK_URL

**Description**: Slack webhook URL for sending workflow notifications.

**How to generate**:

1. Go to your [Slack App](https://api.slack.com/apps) settings
2. Create a new app or select an existing one
3. Navigate to **Incoming Webhooks**
4. Toggle **Activate Incoming Webhooks** to **On**
5. Click **Add New Webhook to Workspace**
6. Select the channel where you want to receive notifications
7. Click **Allow**
8. Copy the **Webhook URL**

**Example**: `https://hooks.slack.com/services/T00000000/B00000000/XXXXXXXXXXXXXXXXXXXX`

## Required Permissions

### AWS IAM Policy

Create an IAM policy with the following permissions:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "ec2:*",
        "vpc:*",
        "s3:*",
        "iam:*",
        "route53:*",
        "elasticloadbalancing:*"
      ],
      "Resource": "*"
    }
  ]
}
```

**⚠️ Note**: For production, use least-privilege principles and restrict resources to specific ARNs.

### GCP IAM Roles

Grant the following roles to your service account:

| Role | Description |
|------|-------------|
| `roles/compute.admin` | Full control of Compute Engine resources |
| `roles/compute.networkAdmin` | Full control of VPC networks |
| `roles/iam.serviceAccountUser` | Act as service accounts |
| `roles/storage.admin` | Full control of Cloud Storage |
| `roles/dns.admin` | Full control of Cloud DNS |

**Command to grant roles**:
```bash
PROJECT_ID="your-project-id"
SERVICE_ACCOUNT="github-actions-deployer@${PROJECT_ID}.iam.gserviceaccount.com"

gcloud projects add-iam-policy-binding ${PROJECT_ID} \
  --member="serviceAccount:${SERVICE_ACCOUNT}" \
  --role="roles/compute.admin"

gcloud projects add-iam-policy-binding ${PROJECT_ID} \
  --member="serviceAccount:${SERVICE_ACCOUNT}" \
  --role="roles/compute.networkAdmin"

gcloud projects add-iam-policy-binding ${PROJECT_ID} \
  --member="serviceAccount:${SERVICE_ACCOUNT}" \
  --role="roles/iam.serviceAccountUser"

gcloud projects add-iam-policy-binding ${PROJECT_ID} \
  --member="serviceAccount:${SERVICE_ACCOUNT}" \
  --role="roles/storage.admin"

gcloud projects add-iam-policy-binding ${PROJECT_ID} \
  --member="serviceAccount:${SERVICE_ACCOUNT}" \
  --role="roles/dns.admin"
```

## Adding Secrets to GitHub

### Method 1: Using GitHub UI

1. Go to your repository
2. Click **Settings** → **Secrets and variables** → **Actions**
3. Click **New repository secret**
4. Enter the secret name (e.g., `AWS_ACCESS_KEY_ID`)
5. Paste the secret value
6. Click **Add secret**
7. Repeat for all secrets

### Method 2: Using GitHub CLI

```bash
# Install GitHub CLI
# macOS
brew install gh

# Login
gh auth login

# Add secrets
gh secret set AWS_ACCESS_KEY_ID
gh secret set AWS_SECRET_ACCESS_KEY
gh secret set GCP_CREDENTIALS
gh secret set SLACK_WEBHOOK_URL
```

### Method 3: Using API

```bash
# Set AWS_ACCESS_KEY_ID
curl -X PUT \
  -H "Authorization: token YOUR_GITHUB_TOKEN" \
  -H "Accept: application/vnd.github.v3+json" \
  https://api.github.com/repos/YOUR_ORG/YOUR_REPO/actions/secrets/AWS_ACCESS_KEY_ID \
  -d '{"encrypted_value":"ENCRYPTED_VALUE","key_id":"KEY_ID"}'
```

**Note**: The API method requires encrypting the secret value using the repository's public key. See [GitHub API documentation](https://docs.github.com/en/rest/actions/secrets) for details.

## Environment-Specific Secrets

If you need different secrets for different environments (e.g., separate AWS accounts for prod and stg), use GitHub Environments:

1. Go to **Settings** → **Environments**
2. Create environments: `project-alpha-prod`, `project-alpha-stg`, etc.
3. Add secrets to each environment

Update the workflow to use environment-specific secrets:

```yaml
- name: Configure AWS Credentials
  uses: aws-actions/configure-aws-credentials@v4
  with:
    aws-access-key-id: ${{ secrets.AWS_ACCESS_KEY_ID }}
    aws-secret-access-key: ${{ secrets.AWS_SECRET_ACCESS_KEY }}
    aws-region: ${{ env.AWS_REGION }}
```

## Testing Secrets

After adding secrets, verify they're working:

1. Create a test workflow:

```yaml
# .github/workflows/test-secrets.yml
name: Test Secrets

on:
  workflow_dispatch:

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - name: Test AWS Credentials
        uses: aws-actions/configure-aws-credentials@v4
        with:
          aws-access-key-id: ${{ secrets.AWS_ACCESS_KEY_ID }}
          aws-secret-access-key: ${{ secrets.AWS_SECRET_ACCESS_KEY }}
          aws-region: us-east-1

      - name: Test GCP Credentials
        uses: google-github-actions/auth@v2
        with:
          credentials_json: ${{ secrets.GCP_CREDENTIALS }}

      - name: Verify AWS
        run: aws sts get-caller-identity

      - name: Verify GCP
        run: gcloud auth list
```

2. Run the workflow from the Actions tab
3. Check the logs to verify credentials are valid

## Security Best Practices

### 1. Rotate Credentials Regularly

**AWS**:
```bash
aws iam create-access-key --user-name github-actions-deployer
aws iam delete-access-key --access-key-id OLD_KEY_ID --user-name github-actions-deployer
```

**GCP**:
```bash
gcloud iam service-accounts keys create key.json \
  --iam-account=github-actions-deployer@PROJECT_ID.iam.gserviceaccount.com
```

### 2. Use Least Privilege

Grant only the minimum permissions needed for the workflow to function.

### 3. Enable MFA

Require MFA for any manual access to the AWS/GCP accounts.

### 4. Monitor Access

Enable CloudTrail (AWS) and Cloud Audit Logs (GCP) to monitor all API calls.

### 5. Use Temporary Credentials

Consider using AWS AssumeRole or GCP Workload Identity Federation for more secure credential management.

### 6. Never Commit Secrets

Never commit secrets to the repository. Use `.gitignore` to exclude any credential files:

```gitignore
# .gitignore
*.pem
*.key
credentials.json
.env
```

## Troubleshooting

### Secret Not Found

**Error**: `Error: Input required and not supplied: secret-name`

**Solution**: Verify the secret name matches exactly (case-sensitive) in both the workflow and GitHub secrets.

### Invalid Credentials

**Error**: `Error: The security token included in the request is invalid`

**Solution**:
- Verify the credentials are correct
- Check if the credentials have expired
- Ensure the IAM user/service account is active

### Insufficient Permissions

**Error**: `User is not authorized to perform: <action>`

**Solution**: Grant the required IAM/GCP roles to the user/service account.

### GCP Credentials Format

**Error**: `Error parsing credentials: unexpected end of JSON input`

**Solution**: Ensure the GCP_CREDENTIALS secret contains the entire JSON file content, including all quotes and braces.

## Additional Resources

- [GitHub Actions Secrets Documentation](https://docs.github.com/en/actions/security-guides/encrypted-secrets)
- [AWS IAM Best Practices](https://docs.aws.amazon.com/IAM/latest/UserGuide/best-practices.html)
- [GCP IAM Best Practices](https://cloud.google.com/iam/docs/best-practices)
- [GitHub Environments Documentation](https://docs.github.com/en/actions/deployment/targeting-different-environments/using-environments-for-deployment)
