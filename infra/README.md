# Azure and AWS playground setup

- [`aws/`](aws/) defines the S3 bucket that holds Azure Terraform state.
- [`azure/`](azure/) defines the Azure network and VM, using the existing playground resource group.

## Configure the playground inputs

1. Start both KodeKloud playgrounds. Collect the active credentials and the resource group assigned to you in Azure. [KodeKloud credential guide](https://github.com/kodekloudhub/community-faq/blob/main/docs/playgrounds.md#how-do-i-connect-remotely-to-a-cloud-playground)
2. Copy [`.env.example`](azure/.env.example) to `infra/azure/.env` if needed. Fill in the cloud credentials and set `AZURE_RESOURCE_GROUP` to the assigned resource group. Leave `AWS_REGION` at `us-east-1` for the default region or set it to the active AWS playground region.
3. Set `SSH_SOURCE_CIDR` to your public IPv4 address with a `/32` suffix. Paste the contents of your SSH public key file between the quotes for `SSH_PUBLIC_KEY`.
4. With GitHub CLI signed in, run the commands below from the repository root. Set `repo` to your fork. The commands create the `azure` environment if needed and upload the inputs as environment secrets.

```bash
repo=thenullrabbit/feedback-hub
environment=$(gh api --paginate "repos/$repo/environments" --jq '.environments[] | select(.name == "azure") | .name')
if [ -z "$environment" ]; then
  gh api --method PUT "repos/$repo/environments/azure" --silent
fi
gh secret set --repo "$repo" --env azure --env-file infra/azure/.env
```

Git ignores `infra/azure/.env`. Keep active credentials in that local file.

## Bootstrap and deploy

1. With [AWS state bucket bootstrap](../.github/workflows/aws-bootstrap.yml) on the default branch, run it manually from GitHub Actions. Terraform creates or reuses the versioned S3 bucket and records its working state at `bootstrap/terraform.tfstate` in that bucket. Run the workflow again when the Azure resource group or AWS playground changes.
2. Review the [Infrastructure CI](../.github/workflows/infra-ci.yml) plan on the pull request. The workflow locates the bucket for the active AWS account and region, then reads Terraform's `backend` output from the bootstrap state to initialize Azure.
3. Merge the reviewed infrastructure changes into `main`. CI generates a plan from the merged commit and applies that saved plan in the same run. To deploy code already on `main` into a fresh playground, run **Infrastructure CI** manually on `main` after the AWS bootstrap succeeds.
