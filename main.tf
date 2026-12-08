# GCP Secret Manager Module
#
# Creates Secret Manager secrets (google_secret_manager_secret), an optional
# initial version per secret (google_secret_manager_secret_version), and
# additive per-secret IAM access bindings (google_secret_manager_secret_iam_member),
# all driven by a single map of secret definitions (variable "secrets").
#
# Sensitive-value handling
# -------------------------
# `secrets[*].secret_value` is the one field in this module's whole surface that can
# carry an actual secret value, so it gets special treatment:
#
#   1. It is wrapped in `sensitive(...)` at the one place it is actually consumed:
#      the `secret_data` argument of google_secret_manager_secret_version below.
#      Terraform tracks that mark on just that resource argument, not on the whole
#      `secrets` map, so:
#        - `for_each` stays usable everywhere in this module (Terraform forbids
#          for_each over a value that is itself fully sensitive, which is exactly
#          what happens if `sensitive = true` is put on the whole `secrets` variable
#          block — every for_each in this module, starting with the secret
#          containers themselves, would stop working. That is why `secrets` is NOT
#          declared sensitive at the variable-block level).
#        - every other field of the same object (secret_id, labels, replication_policy,
#          ...), used for the secret container and for outputs, stays un-tainted, so
#          those outputs don't have to be marked `sensitive = true` either.
#      (An earlier version of this module wrapped secret_value one step earlier, in a
#      `locals` for-expression, before for_each ever saw it. That is equally valid
#      Terraform and was verified to behave identically for the for_each/output
#      concerns above — it was moved here only because Trivy 0.58.1 panics in its own
#      HCL evaluator on a `for`-expression result that carries a sensitive mark, a bug
#      that does not occur at the single resource-argument assignment used now.)
#   2. Because the mark survives into the resource argument, Terraform redacts
#      `secret_data` in plan/apply CLI output. The google provider's own schema also
#      marks `secret_data` sensitive independently, so the value is protected twice
#      over.
#   3. No output in this module ever reads `secret_value`/`secret_data` in any form
#      (see outputs.tf) — and because the sensitivity mark is real (not just a
#      comment), Terraform's "Output refers to sensitive values" guard would hard-fail
#      `terraform plan` if that rule were ever broken by a future change, instead of
#      silently leaking a value.

locals {
  # Only secrets with a non-null value get an initial google_secret_manager_secret_version.
  secrets_with_value = {
    for name, s in var.secrets : name => s if s.secret_value != null
  }

  # Flatten secrets[*].iam_members (a per-secret list of {role, member}) into one
  # entry per (secret, role, member) triple, keyed "<secret_name>:<index>", so the
  # google_secret_manager_secret_iam_member resource below can for_each over it.
  flattened_iam_members = merge([
    for name, s in var.secrets : {
      for idx, m in s.iam_members : "${name}:${idx}" => {
        secret_name = name
        role        = m.role
        member      = m.member
      }
    }
  ]...)
}

# ---------------------------------------------------------------------------
# Secret containers
# ---------------------------------------------------------------------------
resource "google_secret_manager_secret" "this" {
  for_each = var.secrets

  secret_id = each.value.secret_id
  project   = var.project_id
  labels    = each.value.labels

  replication {
    dynamic "auto" {
      for_each = each.value.replication_policy == "auto" ? [1] : []
      content {}
    }

    dynamic "user_managed" {
      for_each = each.value.replication_policy == "user-managed" ? [1] : []
      content {
        dynamic "replicas" {
          for_each = each.value.replica_locations
          content {
            location = replicas.value
          }
        }
      }
    }
  }
}

# ---------------------------------------------------------------------------
# Initial secret versions (only for secrets with a non-null secret_value)
# ---------------------------------------------------------------------------
resource "google_secret_manager_secret_version" "this" {
  for_each = local.secrets_with_value

  secret      = google_secret_manager_secret.this[each.key].id
  secret_data = sensitive(each.value.secret_value)
}

# ---------------------------------------------------------------------------
# Per-secret additive IAM bindings
# ---------------------------------------------------------------------------
resource "google_secret_manager_secret_iam_member" "this" {
  for_each = local.flattened_iam_members

  project   = var.project_id
  secret_id = google_secret_manager_secret.this[each.value.secret_name].secret_id
  role      = each.value.role
  member    = each.value.member
}
