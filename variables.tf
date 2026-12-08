# GCP Secret Manager Module Variables

variable "project_id" {
  description = "GCP project ID the secrets, secret versions, and IAM bindings are created in."
  type        = string
}

variable "secrets" {
  description = <<-EOT
    Map of Secret Manager secrets to manage, keyed by a logical name of your choosing
    (used only to make the map stable and readable; it is not sent to GCP).

    Each entry supports:
      - secret_id: the actual GCP secret ID (what shows up in the console / gcloud).
      - replication_policy: "auto" (default) or "user-managed".
      - replica_locations: list of GCP region IDs to replicate to. Required (non-empty)
        when replication_policy is "user-managed"; ignored otherwise.
      - secret_value: the initial secret value. When set, the module creates one
        google_secret_manager_secret_version with this value. When left null (the
        default), only the secret container is created, with no version — useful
        when the first real value will be populated out-of-band, e.g. by a CI/CD
        pipeline immediately after `terraform apply`. NEVER put a real value in a
        .tf file or a committed .tfvars file: pass it in via an environment variable
        (TF_VAR_...), a CI secret, or a secrets backend. This field carries the most
        sensitive data this module ever touches; see the "Sensitive-value handling"
        header comment in main.tf and "Security Features" in README.md for exactly
        how the module isolates it from every output.
      - labels: arbitrary labels to attach to the secret.
      - iam_members: additive list of {role, member} pairs granting access to this
        specific secret, e.g. {role = "roles/secretmanager.secretAccessor", member =
        "serviceAccount:app@project.iam.gserviceaccount.com"}.
  EOT
  type = map(object({
    secret_id          = string
    replication_policy = optional(string, "auto")
    replica_locations  = optional(list(string), [])
    secret_value       = optional(string, null)
    labels             = optional(map(string), {})
    iam_members = optional(list(object({
      role   = string
      member = string
    })), [])
  }))

  validation {
    condition     = alltrue([for s in var.secrets : contains(["auto", "user-managed"], s.replication_policy)])
    error_message = "replication_policy must be one of: \"auto\", \"user-managed\"."
  }

  validation {
    condition = alltrue([
      for s in var.secrets : s.replication_policy != "user-managed" || length(s.replica_locations) > 0
    ])
    error_message = "replica_locations must have at least one entry when replication_policy is \"user-managed\"."
  }
}
