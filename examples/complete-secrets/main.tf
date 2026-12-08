terraform {
  required_version = ">= 1.5.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 8.0"
    }
  }
}

provider "google" {
  project = "example-project"
}

# Caller-supplied secret values. Defaults are obviously-fake placeholders for
# `terraform validate` only — never real secrets, and never committed as the real
# value. Supply real values via TF_VAR_* / CI secrets at apply time.
variable "db_password" {
  description = "Initial value for the db-password secret. Supply via TF_VAR_db_password or an equivalent CI secret at apply time."
  type        = string
  default     = "CHANGE_ME_do_not_use_in_production"
  sensitive   = true
}

variable "webhook_signing_key" {
  description = "Initial value for the webhook-signing-key secret. Supply via TF_VAR_webhook_signing_key or an equivalent CI secret at apply time."
  type        = string
  default     = "CHANGE_ME_do_not_use_in_production"
  sensitive   = true
}

module "secrets" {
  source = "../.."

  project_id = "example-project"

  secrets = {
    # auto (Google-managed) replication, initial value supplied, IAM accessor granted.
    db_password = {
      secret_id          = "db-password"
      replication_policy = "auto"
      secret_value       = var.db_password
      labels = {
        environment = "example"
        component   = "database"
      }
      iam_members = [
        {
          role   = "roles/secretmanager.secretAccessor"
          member = "serviceAccount:app-runtime@example-project.iam.gserviceaccount.com"
        }
      ]
    }

    # user-managed replication across two explicit regions, initial value supplied.
    webhook_signing_key = {
      secret_id          = "webhook-signing-key"
      replication_policy = "user-managed"
      replica_locations  = ["europe-west1", "europe-west4"]
      secret_value       = var.webhook_signing_key
      labels = {
        environment = "example"
        component   = "webhooks"
      }
      iam_members = [
        {
          role   = "roles/secretmanager.secretAccessor"
          member = "serviceAccount:webhook-processor@example-project.iam.gserviceaccount.com"
        }
      ]
    }

    # Container-only: no secret_value, so no google_secret_manager_secret_version is
    # created. The first real value is expected to be populated out-of-band, e.g. by
    # a CI/CD pipeline immediately after this apply.
    deploy_token = {
      secret_id          = "deploy-token"
      replication_policy = "auto"
      labels = {
        environment = "example"
        component   = "ci-cd"
      }
      iam_members = [
        {
          role   = "roles/secretmanager.secretAccessor"
          member = "serviceAccount:ci-deployer@example-project.iam.gserviceaccount.com"
        },
        {
          role   = "roles/secretmanager.secretVersionManager"
          member = "serviceAccount:ci-deployer@example-project.iam.gserviceaccount.com"
        }
      ]
    }
  }
}

output "secret_ids" {
  value = module.secrets.secret_ids
}

output "secret_names" {
  value = module.secrets.secret_names
}
