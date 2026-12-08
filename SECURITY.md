# Security Policy

## Supported Versions

We actively support the following versions with security updates:

| Version | Supported          |
| ------- | ------------------ |
| 1.x.x   | :white_check_mark: |
| < 1.0   | :x:                |

## Reporting a Vulnerability

If you discover a security vulnerability in this Terraform module, please report it to our security team.

This module handles secret **values** as sensitive Terraform input variables. If you believe a secret value could leak through state, logs, CI output, or a module output in a way this module does not already guard against, please report it as a vulnerability rather than opening a public issue.

### How to Report

1. **Do not create a public GitHub issue** for security vulnerabilities
2. Email security@aircloud.pl with details
3. Include:
   - Description of the vulnerability
   - Steps to reproduce
   - Potential impact
   - Suggested fix (if any)

### Response Timeline

- **Initial Response**: Within 24 hours
- **Vulnerability Assessment**: Within 72 hours
- **Fix Development**: Within 1-2 weeks for critical issues
- **Public Disclosure**: After fix is deployed

## Security Best Practices

This module implements several security best practices:

- **Secret values are sensitive by design**: `secrets[*].secret_value` is declared `sensitive = true`, so Terraform redacts it from plan/apply console output. The module never outputs a secret value, or any attribute derived from one, under any name — not even marked `sensitive = true` — so there is no module-level surface that re-exposes a value already in state.
- **Bring-your-own-value, never a committed value**: the caller is responsible for getting a secret value into the `secret_value` Terraform variable (a CI/CD secret, a prompted input, a secrets backend) — this module never reads, generates, or stores a value anywhere in its own source or examples beyond clearly-fake example placeholders.
- **Container-only is a first-class option**: when `secret_value` is left `null`, the module creates the `google_secret_manager_secret` container with no version at all, so the first real value can be populated out-of-band (e.g. by a CI/CD pipeline immediately after `terraform apply`) instead of ever passing through this module's state as part of a convenience default.
- **Additive, not authoritative, IAM**: access bindings are granted with `google_secret_manager_secret_iam_member`, which only ever adds or removes the single (role, member) pair it manages. The module never uses the authoritative `google_secret_manager_secret_iam_binding`, which would silently remove bindings set elsewhere on every apply. This makes the module safe to compose with other Terraform roots, other instances of this module, and manual `gcloud`/console changes on the same secret.
- **Least privilege by composition**: the module grants exactly the (role, member) pairs listed in `iam_members` per secret — nothing implicit, no wildcard roles, no default-allow.
- **Explicit replication**: `replication_policy` is validated to `"auto"` or `"user-managed"`; `"user-managed"` requires at least one explicit `replica_locations` entry, so there is no silent fallback to a replication shape the caller did not choose.

Terraform state itself is not encrypted by this module — anyone with read access to the state backend can read secret values that were set through `secret_value`. Secure your state backend (encryption at rest, restricted IAM on the state bucket) independently of this module.

## Security Scanning

We use automated tools to scan for vulnerabilities:

- **Checkov**: Infrastructure as Code security scanning
- **TFLint**: Terraform linting and best practices
- **Trivy**: Container and IaC vulnerability scanning

## Contact

For security-related questions: security@aircloud.pl
