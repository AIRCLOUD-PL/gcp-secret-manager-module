# GCP Secret Manager Module Outputs
#
# Deliberately minimal: this module's job is to create secret containers, optional
# initial versions, and IAM bindings — not to re-expose values. Neither output below
# reads secret_value/secret_data in any form, directly or indirectly, so there is no
# output here that could leak a secret value, even one already in Terraform state by
# nature of having set it via secret_value.

output "secret_ids" {
  description = "Map of logical secret name -> full Secret Manager resource ID (\"projects/<project>/secrets/<secret_id>\"). Not sensitive: these are identifiers, not values."
  value       = { for name, s in google_secret_manager_secret.this : name => s.id }
}

output "secret_names" {
  description = "Map of logical secret name -> GCP secret_id (the short name, e.g. \"my-secret\"). Not sensitive: these are identifiers, not values."
  value       = { for name, s in google_secret_manager_secret.this : name => s.secret_id }
}
