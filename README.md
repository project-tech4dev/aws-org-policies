# aws-org-policies

Terraform modules for governing an AWS Organization with organization policies, starting with **tagging**. Written to be copied and adapted by other organizations.

| Module | Purpose |
|---|---|
| [`modules/tag-policy`](modules/tag-policy) | Tag policy: tag key spelling, allowed values, required keys for reports and Terraform plan checks |

Planned: a module for service control policies (SCPs) that block creation of resources missing required tags.

## How tag enforcement works in AWS

Three controls, each doing a different job:

| Control | Blocks? | What it checks |
|---|---|---|
| Service control policy | Yes, before creation | That a required tag is **present** on the create request |
| Tag policy | Only for resource types in `enforced_for` | Key **spelling** and allowed **values** — never presence |
| Terraform `tag_policy_compliance` | Fails `terraform plan` | Required keys from the tag policy, for resources created by Terraform |

A tag policy alone never stops an untagged resource from being created.

## Recommended setup

```
Public repo (this one)              Private repo (your org)
  modules/                            bootstrap/      state bucket, GitHub OIDC roles
  examples/                           live config     module "..." { source = "git::...?ref=<sha>" }
  CI: fmt, validate, offline tests    CI: plan / apply with short-lived AWS credentials
```

- **Keep your live configuration private.** GitHub Actions logs on a public repo are public, and a `terraform plan` of an organization prints account IDs, OU IDs and account emails.
- **Don't run CI in the management account.** Delegate policy management to a member account with an Organizations resource-based delegation policy. SCPs never restrict the management account, so its credentials are the most dangerous ones to hand to CI.
- **No long-lived keys.** Use GitHub OIDC with separate plan (read-only) and apply roles, trusted only for your private repo.
- **Roll out in stages.** Attach to one account, read the compliance report, fix, then widen to OUs.

See [SECURITY.md](SECURITY.md).

## Development

```sh
terraform fmt -recursive
cd modules/tag-policy && terraform init -backend=false && terraform test
```
