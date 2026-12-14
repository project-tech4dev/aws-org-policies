# Security

## Reporting a vulnerability

Please use GitHub's **private vulnerability reporting** (Security tab → Report a vulnerability). Do not open a public issue.

## Design rules this repository follows

- **Public code, private configuration.** This repo holds reusable modules and placeholder examples only. Each organization's real IDs, emails and state live in its own private repo, which uses these modules pinned to a commit SHA.
- **No credentials in public CI.** The workflows here only run `fmt`, `validate` and offline `terraform test` with a mocked provider. They have no `id-token` permission and use no secrets, so a pull request from a fork has nothing to steal.
- **Pinned dependencies.** GitHub Actions are pinned to full commit SHAs.
- **No secrets in git.** `*.tfvars` and state files are git-ignored; gitleaks runs as a pre-commit hook. Enable GitHub secret scanning and push protection on the repo.
