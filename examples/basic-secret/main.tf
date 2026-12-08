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

# Caller-supplied secret value. The default below is an obviously-fake placeholder
# for `terraform validate` to run against — it is NOT a real secret. Pass a real
# value at apply time via TF_VAR_app_api_key (a CI secret, a prompted input, ...),
# never by editing this file or a committed .tfvars file.
variable "app_api_key" {
  description = "Initial value for the app-api-key secret. Supply via TF_VAR_app_api_key or an equivalent CI secret at apply time."
  type        = string
  default     = "CHANGE_ME_do_not_use_in_production"
  sensitive   = true
}

# One secret, auto (Google-managed) replication, with an initial version set from
# a sensitive input variable.
module "secrets" {
  source = "../.."

  project_id = "example-project"

  secrets = {
    app_api_key = {
      secret_id          = "app-api-key"
      replication_policy = "auto"
      secret_value       = var.app_api_key
      labels = {
        environment = "example"
      }
    }
  }
}

output "secret_ids" {
  value = module.secrets.secret_ids
}

output "secret_names" {
  value = module.secrets.secret_names
}
