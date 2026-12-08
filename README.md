<p align="center">
  <a href="https://aircloud.com.pl"><img src=".github/assets/banner.png" alt="AIRCLOUD: DevOps, cloud and AI engineering" width="100%"></a>
</p>

# gcp-secret-manager-module

**GCP Secret Manager Terraform module — parameterised, google 8.x, CI-validated.**

[![CI](https://github.com/AIRCLOUD-PL/gcp-secret-manager-module/actions/workflows/ci.yml/badge.svg)](https://github.com/AIRCLOUD-PL/gcp-secret-manager-module/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Release](https://img.shields.io/github/v/release/AIRCLOUD-PL/gcp-secret-manager-module?sort=semver)](https://github.com/AIRCLOUD-PL/gcp-secret-manager-module/releases)

This Terraform module manages GCP Secret Manager secrets, their initial versions, and per-secret IAM access bindings, driven by a single map of secret definitions.

## Features

- **Any number of secrets in one call**: a `secrets` map manages any number of secret containers, keyed by a logical name of your choosing.
- **Auto or user-managed replication**: `replication_policy` picks Google-managed automatic replication or explicit region replicas via `replica_locations` (required, non-empty, when `replication_policy = "user-managed"`).
- **Container-only secrets are a first-class option**: leave `secret_value` unset to create just the secret container, with no version — useful when the first real value is populated out-of-band, e.g. by a CI/CD pipeline immediately after `terraform apply`.
- **Additive, composable IAM**: per-secret `iam_members` use `google_secret_manager_secret_iam_member`, never `google_secret_manager_secret_iam_binding` — see "Security Features".
- **Sensitive-by-design value handling**: `secret_value` is treated as sensitive the moment it enters the module, and no output in this module ever re-exposes a secret value — see "Security Features" and `main.tf`.

## Usage

Pin the module to a release tag:

```hcl
module "secrets" {
  source = "git::https://github.com/AIRCLOUD-PL/gcp-secret-manager-module.git?ref=v1.0.1"

  # required inputs
  project_id = "..."
  secrets    = {}
}
```

All inputs and outputs are listed in the generated reference below ([Inputs](#inputs), [Outputs](#outputs)). Worked examples live in [`examples/`](examples/).

```hcl
module "secrets" {
  source = "git::https://github.com/AIRCLOUD-PL/gcp-secret-manager-module.git?ref=v1.0.1"

  project_id = "my-project-123"

  secrets = {
    db_password = {
      secret_id          = "db-password"
      replication_policy = "auto"
      # Never hardcode a real value here. Pass it in via TF_VAR_db_password (a CI
      # secret, a prompted input, a secrets backend, ...) at apply time.
      secret_value = var.db_password

      iam_members = [
        {
          role   = "roles/secretmanager.secretAccessor"
          member = "serviceAccount:app-runtime@my-project-123.iam.gserviceaccount.com"
        }
      ]
    }

    # Container-only: no secret_value, so no version is created here. A CI/CD
    # pipeline populates the first real value after this apply.
    deploy_token = {
      secret_id          = "deploy-token"
      replication_policy = "user-managed"
      replica_locations  = ["europe-west1", "europe-west4"]
    }
  }
}
```

## Security Features

- **Sensitive secret values, isolated at the point of use**: `secret_value` is wrapped in Terraform's `sensitive(...)` right where it is consumed — the `secret_data` argument of `google_secret_manager_secret_version` in `main.tf` — tainting only that resource argument, not the whole `secrets` map. That keeps `for_each` usable everywhere in this module (Terraform refuses `for_each` over a value that is itself fully sensitive, which is exactly what marking the whole `secrets` variable `sensitive = true` would cause) while every other field of the same secret (its ID, labels, replication policy, ...) stays untainted, so identifier outputs don't need `sensitive = true` either. `secret_data` is also marked sensitive by the provider's own schema, so the value is redacted from plan/apply output twice over. See the "Sensitive-value handling" header comment in `main.tf` for the full reasoning, including why `sensitive(...)` is applied at the resource argument rather than one step earlier in a `locals` expression.
- **No value outputs, anywhere**: `outputs.tf` only ever exposes `secret_ids` and `secret_names` — identifiers, never values. No output reads `secret_value`/`secret_data` in any form, directly or indirectly. Because the sensitivity mark above is real (not just a comment), any future change that tried to output a secret value would hard-fail `terraform plan` with "Output refers to sensitive values" instead of silently leaking it.
- **Bring-your-own-value, never a committed one**: the module never reads, generates, or stores a secret value anywhere in its own source. The caller supplies it via a Terraform variable backed by a CI secret, a prompted input, or a secrets backend — never a `.tf` file or a committed `.tfvars` file. Both examples use obviously-fake placeholder defaults (`CHANGE_ME_do_not_use_in_production`) purely so `terraform validate` has something to type-check against.
- **Container-only is explicit, not implicit**: when `secret_value` is `null` (the default), the module creates only the `google_secret_manager_secret` container, with no `google_secret_manager_secret_version` at all — so a secret can exist in Terraform state before any value does, for callers who populate the first value out-of-band (e.g. a CI/CD pipeline immediately after `apply`).
- **Additive, not authoritative, IAM**: `iam_members` is applied with `google_secret_manager_secret_iam_member`, which only ever adds or removes the single (role, member) pair it manages. The module never uses the authoritative `google_secret_manager_secret_iam_binding`, which would silently remove bindings set elsewhere on every apply — so this module is safe to compose with other Terraform roots, other instances of itself, and manual `gcloud`/console changes on the same secret.
- **Explicit replication, no silent fallback**: `replication_policy` is validated to `"auto"` or `"user-managed"`; choosing `"user-managed"` requires at least one explicit `replica_locations` entry.

## Examples

See the [examples](./examples/) directory for complete usage examples:

- [Basic Secret](./examples/basic-secret/) — one secret, auto replication, initial value set from a sensitive input variable.
- [Complete Secrets](./examples/complete-secrets/) — auto and user-managed replication side by side, a container-only secret with no initial value, and IAM accessor bindings.

## Contributing

Please read our [contributing guidelines](CONTRIBUTING.md) before submitting pull requests.

## License

This module is licensed under the MIT License. See [LICENSE](LICENSE) for details.

## Reference

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.5.0 |
| <a name="requirement_google"></a> [google](#requirement\_google) | ~> 8.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_google"></a> [google](#provider\_google) | 8.12.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [google_secret_manager_secret.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/secret_manager_secret) | resource |
| [google_secret_manager_secret_iam_member.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/secret_manager_secret_iam_member) | resource |
| [google_secret_manager_secret_version.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/secret_manager_secret_version) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_project_id"></a> [project\_id](#input\_project\_id) | GCP project ID the secrets, secret versions, and IAM bindings are created in. | `string` | n/a | yes |
| <a name="input_secrets"></a> [secrets](#input\_secrets) | Map of Secret Manager secrets to manage, keyed by a logical name of your choosing<br/>(used only to make the map stable and readable; it is not sent to GCP).<br/><br/>Each entry supports:<br/>  - secret\_id: the actual GCP secret ID (what shows up in the console / gcloud).<br/>  - replication\_policy: "auto" (default) or "user-managed".<br/>  - replica\_locations: list of GCP region IDs to replicate to. Required (non-empty)<br/>    when replication\_policy is "user-managed"; ignored otherwise.<br/>  - secret\_value: the initial secret value. When set, the module creates one<br/>    google\_secret\_manager\_secret\_version with this value. When left null (the<br/>    default), only the secret container is created, with no version — useful<br/>    when the first real value will be populated out-of-band, e.g. by a CI/CD<br/>    pipeline immediately after `terraform apply`. NEVER put a real value in a<br/>    .tf file or a committed .tfvars file: pass it in via an environment variable<br/>    (TF\_VAR\_...), a CI secret, or a secrets backend. This field carries the most<br/>    sensitive data this module ever touches; see the "Sensitive-value handling"<br/>    header comment in main.tf and "Security Features" in README.md for exactly<br/>    how the module isolates it from every output.<br/>  - labels: arbitrary labels to attach to the secret.<br/>  - iam\_members: additive list of {role, member} pairs granting access to this<br/>    specific secret, e.g. {role = "roles/secretmanager.secretAccessor", member =<br/>    "serviceAccount:app@project.iam.gserviceaccount.com"}. | <pre>map(object({<br/>    secret_id          = string<br/>    replication_policy = optional(string, "auto")<br/>    replica_locations  = optional(list(string), [])<br/>    secret_value       = optional(string, null)<br/>    labels             = optional(map(string), {})<br/>    iam_members = optional(list(object({<br/>      role   = string<br/>      member = string<br/>    })), [])<br/>  }))</pre> | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_secret_ids"></a> [secret\_ids](#output\_secret\_ids) | Map of logical secret name -> full Secret Manager resource ID ("projects/<project>/secrets/<secret\_id>"). Not sensitive: these are identifiers, not values. |
| <a name="output_secret_names"></a> [secret\_names](#output\_secret\_names) | Map of logical secret name -> GCP secret\_id (the short name, e.g. "my-secret"). Not sensitive: these are identifiers, not values. |
<!-- END_TF_DOCS -->

---

## Part of the AIRCLOUD Terraform module catalog

Browse all modules with usage snippets in the [module catalog](https://aircloud-pl.github.io/) or on [github.com/AIRCLOUD-PL](https://github.com/AIRCLOUD-PL). Built and maintained by [AIRCLOUD](https://aircloud.com.pl): DevOps, cloud and AI engineering. Need a hand with GCP landing zones or platform engineering? See [aircloud.com.pl/consulting](https://aircloud.com.pl/consulting).
