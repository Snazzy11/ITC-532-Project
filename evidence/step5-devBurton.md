
### 1
$ tofu -chdir=terraform/stacks/app validate -no-color
Success! The configuration is valid.

[exit 0]

### 1
$ tofu -chdir=terraform/stacks/app plan -no-color

Error: Invalid value for variable

  on main.tf line 70, in module "app_env":
  70:   name        = "App_Env"
    ├────────────────
    │ var.name is "App_Env"

name must be a lowercase Kubernetes name: letters, digits and hyphens,
starting and ending with a letter or digit, at most 63 characters.

This was checked by the validation rule at
../../modules/settings/variables.tf:5,3-13.

[exit 1]

### 1
$ tofu -chdir=terraform/stacks/app plan -out=tfplan -no-color

OpenTofu used the selected providers to generate the following execution
plan. Resource actions are indicated with the following symbols:
  + create

OpenTofu will perform the following actions:

  # kubernetes_limit_range_v1.env will be created
  + resource "kubernetes_limit_range_v1" "env" {
      + id = (known after apply)

      + metadata {
          + generation       = (known after apply)
          + labels           = {
              + "app.kubernetes.io/managed-by" = "opentofu"
              + "environment"                  = "default"
            }
          + name             = "project-limits"
          + namespace        = "project-default"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }

      + spec {
          + limit {
              + default         = {
                  + "cpu"    = "200m"
                  + "memory" = "256Mi"
                }
              + default_request = {
                  + "cpu"    = "50m"
                  + "memory" = "64Mi"
                }
              + type            = "Container"
            }
        }
    }

  # kubernetes_namespace_v1.env will be created
  + resource "kubernetes_namespace_v1" "env" {
      + id                               = (known after apply)
      + wait_for_default_service_account = false

      + metadata {
          + generation       = (known after apply)
          + labels           = {
              + "app.kubernetes.io/managed-by"       = "opentofu"
              + "environment"                        = "default"
              + "pod-security.kubernetes.io/enforce" = "baseline"
              + "tier"                               = "scratch"
            }
          + name             = "project-default"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }
    }

  # kubernetes_resource_quota_v1.env will be created
  + resource "kubernetes_resource_quota_v1" "env" {
      + id = (known after apply)

      + metadata {
          + generation       = (known after apply)
          + labels           = {
              + "app.kubernetes.io/managed-by" = "opentofu"
              + "environment"                  = "default"
            }
          + name             = "project-quota"
          + namespace        = "project-default"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }

      + spec {
          + hard = {
              + "pods" = "10"
            }
        }
    }

  # module.api_env.kubernetes_config_map_v1.this will be created
  + resource "kubernetes_config_map_v1" "this" {
      + data = {
          + "SERVICE" = "api"
        }
      + id   = (known after apply)

      + metadata {
          + generation       = (known after apply)
          + labels           = {
              + "app.kubernetes.io/managed-by" = "opentofu"
              + "environment"                  = "default"
            }
          + name             = "api-env"
          + namespace        = "project-default"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }
    }

  # module.api_env.kubernetes_secret_v1.this will be created
  + resource "kubernetes_secret_v1" "this" {
      + binary_data_wo                 = (write-only attribute)
      + data                           = (sensitive value)
      + data_wo                        = (write-only attribute)
      + id                             = (known after apply)
      + type                           = "Opaque"
      + wait_for_service_account_token = true

      + metadata {
          + generation       = (known after apply)
          + labels           = {
              + "app.kubernetes.io/managed-by" = "opentofu"
              + "environment"                  = "default"
            }
          + name             = "api-env"
          + namespace        = "project-default"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }
    }

  # module.app_env.kubernetes_config_map_v1.this will be created
  + resource "kubernetes_config_map_v1" "this" {
      + data = {
          + "ENVIRONMENT" = "default"
          + "TIER"        = "scratch"
        }
      + id   = (known after apply)

      + metadata {
          + generation       = (known after apply)
          + labels           = {
              + "app.kubernetes.io/managed-by" = "opentofu"
              + "environment"                  = "default"
            }
          + name             = "app-env"
          + namespace        = "project-default"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }
    }

  # module.app_env.kubernetes_secret_v1.this will be created
  + resource "kubernetes_secret_v1" "this" {
      + binary_data_wo                 = (write-only attribute)
      + data                           = (sensitive value)
      + data_wo                        = (write-only attribute)
      + id                             = (known after apply)
      + type                           = "Opaque"
      + wait_for_service_account_token = true

      + metadata {
          + generation       = (known after apply)
          + labels           = {
              + "app.kubernetes.io/managed-by" = "opentofu"
              + "environment"                  = "default"
            }
          + name             = "app-env"
          + namespace        = "project-default"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }
    }

Plan: 7 to add, 0 to change, 0 to destroy.

Changes to Outputs:
  + namespace            = "project-default"
  + settings_config_maps = [
      + "app-env",
      + "api-env",
    ]

─────────────────────────────────────────────────────────────────────────────

Saved the plan to: tfplan

To perform exactly these actions, run the following command to apply:
    tofu apply "tfplan"

[exit 0]

### 1
$ tofu -chdir=terraform/stacks/app apply -no-color tfplan
kubernetes_namespace_v1.env: Creating...
kubernetes_namespace_v1.env: Creation complete after 0s [id=project-default]
module.api_env.kubernetes_config_map_v1.this: Creating...
kubernetes_limit_range_v1.env: Creating...
kubernetes_resource_quota_v1.env: Creating...
module.app_env.kubernetes_config_map_v1.this: Creating...
module.app_env.kubernetes_secret_v1.this: Creating...
module.api_env.kubernetes_secret_v1.this: Creating...
module.api_env.kubernetes_config_map_v1.this: Creation complete after 0s [id=project-default/api-env]
module.app_env.kubernetes_config_map_v1.this: Creation complete after 0s [id=project-default/app-env]
module.app_env.kubernetes_secret_v1.this: Creation complete after 0s [id=project-default/app-env]
module.api_env.kubernetes_secret_v1.this: Creation complete after 0s [id=project-default/api-env]
kubernetes_limit_range_v1.env: Creation complete after 0s [id=project-default/project-limits]
kubernetes_resource_quota_v1.env: Creation complete after 1s [id=project-default/project-quota]

Apply complete! Resources: 7 added, 0 changed, 0 destroyed.

Outputs:

namespace = "project-default"
settings_config_maps = [
  "app-env",
  "api-env",
]

[exit 0]

### 1
$ tofu -chdir=terraform/stacks/app state list
kubernetes_limit_range_v1.env
kubernetes_namespace_v1.env
kubernetes_resource_quota_v1.env
module.api_env.kubernetes_config_map_v1.this
module.api_env.kubernetes_secret_v1.this
module.app_env.kubernetes_config_map_v1.this
module.app_env.kubernetes_secret_v1.this

[exit 0]

### 2
$ tofu -chdir=terraform/stacks/app init -migrate-state -force-copy -no-color

Initializing the backend...

Successfully configured the backend "kubernetes"! OpenTofu will automatically
use this backend unless the backend configuration changes.
Initializing modules...

Initializing provider plugins...
- Reusing previous version of hashicorp/kubernetes from the dependency lock file
- Using previously-installed hashicorp/kubernetes v3.3.0

OpenTofu has been successfully initialized!

You may now begin working with OpenTofu. Try running "tofu plan" to see
any changes that are required for your infrastructure. All OpenTofu commands
should now work.

If you ever set or change modules or backend configuration for OpenTofu,
rerun this command to reinitialize your working directory. If you forget, other
commands will detect it and remind you to do so if necessary.

[exit 0]

### 2
$ kubectl get secret -n default -l tfstateSecretSuffix=project
NAME                      TYPE     DATA   AGE
tfstate-default-project   Opaque   1      3s

[exit 0]

### 3
$ ./scripts/deploy.sh dev

Initializing the backend...
Initializing modules...

Initializing provider plugins...
- Reusing previous version of hashicorp/kubernetes from the dependency lock file
- Using previously-installed hashicorp/kubernetes v3.3.0

OpenTofu has been successfully initialized!

You may now begin working with OpenTofu. Try running "tofu plan" to see
any changes that are required for your infrastructure. All OpenTofu commands
should now work.

If you ever set or change modules or backend configuration for OpenTofu,
rerun this command to reinitialize your working directory. If you forget, other
commands will detect it and remind you to do so if necessary.
Created and switched to workspace "dev"!

You're now on a new, empty workspace. Workspaces isolate their state,
so if you run "tofu plan" OpenTofu will not see any existing state
for this configuration.
Success! The configuration is valid.

OpenTofu used the selected providers to generate the following execution
plan. Resource actions are indicated with the following symbols:
  + create

OpenTofu will perform the following actions:

  # kubernetes_limit_range_v1.env will be created
  + resource "kubernetes_limit_range_v1" "env" {
      + id = (known after apply)

      + metadata {
          + generation       = (known after apply)
          + labels           = {
              + "app.kubernetes.io/managed-by" = "opentofu"
              + "environment"                  = "dev"
            }
          + name             = "project-limits"
          + namespace        = "project-dev"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }

      + spec {
          + limit {
              + default         = {
                  + "cpu"    = "200m"
                  + "memory" = "256Mi"
                }
              + default_request = {
                  + "cpu"    = "50m"
                  + "memory" = "64Mi"
                }
              + type            = "Container"
            }
        }
    }

  # kubernetes_namespace_v1.env will be created
  + resource "kubernetes_namespace_v1" "env" {
      + id                               = (known after apply)
      + wait_for_default_service_account = false

      + metadata {
          + generation       = (known after apply)
          + labels           = {
              + "app.kubernetes.io/managed-by"       = "opentofu"
              + "environment"                        = "dev"
              + "pod-security.kubernetes.io/enforce" = "baseline"
              + "tier"                               = "development"
            }
          + name             = "project-dev"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }
    }

  # kubernetes_resource_quota_v1.env will be created
  + resource "kubernetes_resource_quota_v1" "env" {
      + id = (known after apply)

      + metadata {
          + generation       = (known after apply)
          + labels           = {
              + "app.kubernetes.io/managed-by" = "opentofu"
              + "environment"                  = "dev"
            }
          + name             = "project-quota"
          + namespace        = "project-dev"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }

      + spec {
          + hard = {
              + "pods" = "20"
            }
        }
    }

  # module.api_env.kubernetes_config_map_v1.this will be created
  + resource "kubernetes_config_map_v1" "this" {
      + data = {
          + "SERVICE" = "api"
        }
      + id   = (known after apply)

      + metadata {
          + generation       = (known after apply)
          + labels           = {
              + "app.kubernetes.io/managed-by" = "opentofu"
              + "environment"                  = "dev"
            }
          + name             = "api-env"
          + namespace        = "project-dev"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }
    }

  # module.api_env.kubernetes_secret_v1.this will be created
  + resource "kubernetes_secret_v1" "this" {
      + binary_data_wo                 = (write-only attribute)
      + data                           = (sensitive value)
      + data_wo                        = (write-only attribute)
      + id                             = (known after apply)
      + type                           = "Opaque"
      + wait_for_service_account_token = true

      + metadata {
          + generation       = (known after apply)
          + labels           = {
              + "app.kubernetes.io/managed-by" = "opentofu"
              + "environment"                  = "dev"
            }
          + name             = "api-env"
          + namespace        = "project-dev"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }
    }

  # module.app_env.kubernetes_config_map_v1.this will be created
  + resource "kubernetes_config_map_v1" "this" {
      + data = {
          + "ENVIRONMENT" = "dev"
          + "TIER"        = "development"
        }
      + id   = (known after apply)

      + metadata {
          + generation       = (known after apply)
          + labels           = {
              + "app.kubernetes.io/managed-by" = "opentofu"
              + "environment"                  = "dev"
            }
          + name             = "app-env"
          + namespace        = "project-dev"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }
    }

  # module.app_env.kubernetes_secret_v1.this will be created
  + resource "kubernetes_secret_v1" "this" {
      + binary_data_wo                 = (write-only attribute)
      + data                           = (sensitive value)
      + data_wo                        = (write-only attribute)
      + id                             = (known after apply)
      + type                           = "Opaque"
      + wait_for_service_account_token = true

      + metadata {
          + generation       = (known after apply)
          + labels           = {
              + "app.kubernetes.io/managed-by" = "opentofu"
              + "environment"                  = "dev"
            }
          + name             = "app-env"
          + namespace        = "project-dev"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }
    }

Plan: 7 to add, 0 to change, 0 to destroy.

Changes to Outputs:
  + namespace            = "project-dev"
  + settings_config_maps = [
      + "app-env",
      + "api-env",
    ]

─────────────────────────────────────────────────────────────────────────────

Saved the plan to: tfplan

To perform exactly these actions, run the following command to apply:
    tofu apply "tfplan"
PLAN EXITED 2, CHANGES DETECTED
kubernetes_namespace_v1.env: Creating...
kubernetes_namespace_v1.env: Creation complete after 0s [id=project-dev]
kubernetes_resource_quota_v1.env: Creating...
module.api_env.kubernetes_config_map_v1.this: Creating...
kubernetes_limit_range_v1.env: Creating...
module.app_env.kubernetes_config_map_v1.this: Creating...
module.api_env.kubernetes_secret_v1.this: Creating...
module.app_env.kubernetes_secret_v1.this: Creating...
module.api_env.kubernetes_config_map_v1.this: Creation complete after 0s [id=project-dev/api-env]
module.app_env.kubernetes_config_map_v1.this: Creation complete after 0s [id=project-dev/app-env]
module.api_env.kubernetes_secret_v1.this: Creation complete after 0s [id=project-dev/api-env]
module.app_env.kubernetes_secret_v1.this: Creation complete after 0s [id=project-dev/app-env]
kubernetes_limit_range_v1.env: Creation complete after 0s [id=project-dev/project-limits]
kubernetes_resource_quota_v1.env: Creation complete after 0s [id=project-dev/project-quota]

Apply complete! Resources: 7 added, 0 changed, 0 destroyed.

Outputs:

namespace = "project-dev"
settings_config_maps = [
  "app-env",
  "api-env",
]
no k8s/overlays/dev yet, so the overlay step is skipped

[exit 0]

### 3
$ ./scripts/deploy.sh dev

Initializing the backend...
Initializing modules...

Initializing provider plugins...
- Reusing previous version of hashicorp/kubernetes from the dependency lock file
- Using previously-installed hashicorp/kubernetes v3.3.0

OpenTofu has been successfully initialized!

You may now begin working with OpenTofu. Try running "tofu plan" to see
any changes that are required for your infrastructure. All OpenTofu commands
should now work.

If you ever set or change modules or backend configuration for OpenTofu,
rerun this command to reinitialize your working directory. If you forget, other
commands will detect it and remind you to do so if necessary.
main.tf

[exit 3]

### 3
$ ./scripts/deploy.sh staging

Initializing the backend...
Initializing modules...

Initializing provider plugins...
- Reusing previous version of hashicorp/kubernetes from the dependency lock file
- Using previously-installed hashicorp/kubernetes v3.3.0

OpenTofu has been successfully initialized!

You may now begin working with OpenTofu. Try running "tofu plan" to see
any changes that are required for your infrastructure. All OpenTofu commands
should now work.

If you ever set or change modules or backend configuration for OpenTofu,
rerun this command to reinitialize your working directory. If you forget, other
commands will detect it and remind you to do so if necessary.
Created and switched to workspace "staging"!

You're now on a new, empty workspace. Workspaces isolate their state,
so if you run "tofu plan" OpenTofu will not see any existing state
for this configuration.
Success! The configuration is valid.

OpenTofu used the selected providers to generate the following execution
plan. Resource actions are indicated with the following symbols:
  + create

OpenTofu will perform the following actions:

  # kubernetes_limit_range_v1.env will be created
  + resource "kubernetes_limit_range_v1" "env" {
      + id = (known after apply)

      + metadata {
          + generation       = (known after apply)
          + labels           = {
              + "app.kubernetes.io/managed-by" = "opentofu"
              + "environment"                  = "staging"
            }
          + name             = "project-limits"
          + namespace        = "project-staging"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }

      + spec {
          + limit {
              + default         = {
                  + "cpu"    = "300m"
                  + "memory" = "256Mi"
                }
              + default_request = {
                  + "cpu"    = "50m"
                  + "memory" = "64Mi"
                }
              + type            = "Container"
            }
        }
    }

  # kubernetes_namespace_v1.env will be created
  + resource "kubernetes_namespace_v1" "env" {
      + id                               = (known after apply)
      + wait_for_default_service_account = false

      + metadata {
          + generation       = (known after apply)
          + labels           = {
              + "app.kubernetes.io/managed-by"       = "opentofu"
              + "environment"                        = "staging"
              + "pod-security.kubernetes.io/enforce" = "baseline"
              + "tier"                               = "pre-production"
            }
          + name             = "project-staging"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }
    }

  # kubernetes_resource_quota_v1.env will be created
  + resource "kubernetes_resource_quota_v1" "env" {
      + id = (known after apply)

      + metadata {
          + generation       = (known after apply)
          + labels           = {
              + "app.kubernetes.io/managed-by" = "opentofu"
              + "environment"                  = "staging"
            }
          + name             = "project-quota"
          + namespace        = "project-staging"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }

      + spec {
          + hard = {
              + "pods" = "30"
            }
        }
    }

  # module.api_env.kubernetes_config_map_v1.this will be created
  + resource "kubernetes_config_map_v1" "this" {
      + data = {
          + "SERVICE" = "api"
        }
      + id   = (known after apply)

      + metadata {
          + generation       = (known after apply)
          + labels           = {
              + "app.kubernetes.io/managed-by" = "opentofu"
              + "environment"                  = "staging"
            }
          + name             = "api-env"
          + namespace        = "project-staging"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }
    }

  # module.api_env.kubernetes_secret_v1.this will be created
  + resource "kubernetes_secret_v1" "this" {
      + binary_data_wo                 = (write-only attribute)
      + data                           = (sensitive value)
      + data_wo                        = (write-only attribute)
      + id                             = (known after apply)
      + type                           = "Opaque"
      + wait_for_service_account_token = true

      + metadata {
          + generation       = (known after apply)
          + labels           = {
              + "app.kubernetes.io/managed-by" = "opentofu"
              + "environment"                  = "staging"
            }
          + name             = "api-env"
          + namespace        = "project-staging"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }
    }

  # module.app_env.kubernetes_config_map_v1.this will be created
  + resource "kubernetes_config_map_v1" "this" {
      + data = {
          + "ENVIRONMENT" = "staging"
          + "TIER"        = "pre-production"
        }
      + id   = (known after apply)

      + metadata {
          + generation       = (known after apply)
          + labels           = {
              + "app.kubernetes.io/managed-by" = "opentofu"
              + "environment"                  = "staging"
            }
          + name             = "app-env"
          + namespace        = "project-staging"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }
    }

  # module.app_env.kubernetes_secret_v1.this will be created
  + resource "kubernetes_secret_v1" "this" {
      + binary_data_wo                 = (write-only attribute)
      + data                           = (sensitive value)
      + data_wo                        = (write-only attribute)
      + id                             = (known after apply)
      + type                           = "Opaque"
      + wait_for_service_account_token = true

      + metadata {
          + generation       = (known after apply)
          + labels           = {
              + "app.kubernetes.io/managed-by" = "opentofu"
              + "environment"                  = "staging"
            }
          + name             = "app-env"
          + namespace        = "project-staging"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }
    }

Plan: 7 to add, 0 to change, 0 to destroy.

Changes to Outputs:
  + namespace            = "project-staging"
  + settings_config_maps = [
      + "app-env",
      + "api-env",
    ]

─────────────────────────────────────────────────────────────────────────────

Saved the plan to: tfplan

To perform exactly these actions, run the following command to apply:
    tofu apply "tfplan"
PLAN EXITED 2, CHANGES DETECTED
kubernetes_namespace_v1.env: Creating...
kubernetes_namespace_v1.env: Creation complete after 0s [id=project-staging]
module.api_env.kubernetes_config_map_v1.this: Creating...
kubernetes_limit_range_v1.env: Creating...
module.app_env.kubernetes_config_map_v1.this: Creating...
kubernetes_resource_quota_v1.env: Creating...
module.app_env.kubernetes_secret_v1.this: Creating...
module.api_env.kubernetes_secret_v1.this: Creating...
module.app_env.kubernetes_secret_v1.this: Creation complete after 0s [id=project-staging/app-env]
module.api_env.kubernetes_config_map_v1.this: Creation complete after 0s [id=project-staging/api-env]
kubernetes_limit_range_v1.env: Creation complete after 0s [id=project-staging/project-limits]
module.api_env.kubernetes_secret_v1.this: Creation complete after 0s [id=project-staging/api-env]
module.app_env.kubernetes_config_map_v1.this: Creation complete after 0s [id=project-staging/app-env]
kubernetes_resource_quota_v1.env: Creation complete after 0s [id=project-staging/project-quota]

Apply complete! Resources: 7 added, 0 changed, 0 destroyed.

Outputs:

namespace = "project-staging"
settings_config_maps = [
  "app-env",
  "api-env",
]
no k8s/overlays/staging yet, so the overlay step is skipped

[exit 0]

### 3
$ ./scripts/deploy.sh prod

Initializing the backend...
Initializing modules...

Initializing provider plugins...
- Reusing previous version of hashicorp/kubernetes from the dependency lock file
- Using previously-installed hashicorp/kubernetes v3.3.0

OpenTofu has been successfully initialized!

You may now begin working with OpenTofu. Try running "tofu plan" to see
any changes that are required for your infrastructure. All OpenTofu commands
should now work.

If you ever set or change modules or backend configuration for OpenTofu,
rerun this command to reinitialize your working directory. If you forget, other
commands will detect it and remind you to do so if necessary.
Created and switched to workspace "prod"!

You're now on a new, empty workspace. Workspaces isolate their state,
so if you run "tofu plan" OpenTofu will not see any existing state
for this configuration.
Success! The configuration is valid.

OpenTofu used the selected providers to generate the following execution
plan. Resource actions are indicated with the following symbols:
  + create

OpenTofu will perform the following actions:

  # kubernetes_limit_range_v1.env will be created
  + resource "kubernetes_limit_range_v1" "env" {
      + id = (known after apply)

      + metadata {
          + generation       = (known after apply)
          + labels           = {
              + "app.kubernetes.io/managed-by" = "opentofu"
              + "environment"                  = "prod"
            }
          + name             = "project-limits"
          + namespace        = "project-prod"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }

      + spec {
          + limit {
              + default         = {
                  + "cpu"    = "500m"
                  + "memory" = "256Mi"
                }
              + default_request = {
                  + "cpu"    = "50m"
                  + "memory" = "64Mi"
                }
              + type            = "Container"
            }
        }
    }

  # kubernetes_namespace_v1.env will be created
  + resource "kubernetes_namespace_v1" "env" {
      + id                               = (known after apply)
      + wait_for_default_service_account = false

      + metadata {
          + generation       = (known after apply)
          + labels           = {
              + "app.kubernetes.io/managed-by"       = "opentofu"
              + "environment"                        = "prod"
              + "pod-security.kubernetes.io/enforce" = "baseline"
              + "tier"                               = "production"
            }
          + name             = "project-prod"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }
    }

  # kubernetes_resource_quota_v1.env will be created
  + resource "kubernetes_resource_quota_v1" "env" {
      + id = (known after apply)

      + metadata {
          + generation       = (known after apply)
          + labels           = {
              + "app.kubernetes.io/managed-by" = "opentofu"
              + "environment"                  = "prod"
            }
          + name             = "project-quota"
          + namespace        = "project-prod"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }

      + spec {
          + hard = {
              + "pods" = "50"
            }
        }
    }

  # module.api_env.kubernetes_config_map_v1.this will be created
  + resource "kubernetes_config_map_v1" "this" {
      + data = {
          + "SERVICE" = "api"
        }
      + id   = (known after apply)

      + metadata {
          + generation       = (known after apply)
          + labels           = {
              + "app.kubernetes.io/managed-by" = "opentofu"
              + "environment"                  = "prod"
            }
          + name             = "api-env"
          + namespace        = "project-prod"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }
    }

  # module.api_env.kubernetes_secret_v1.this will be created
  + resource "kubernetes_secret_v1" "this" {
      + binary_data_wo                 = (write-only attribute)
      + data                           = (sensitive value)
      + data_wo                        = (write-only attribute)
      + id                             = (known after apply)
      + type                           = "Opaque"
      + wait_for_service_account_token = true

      + metadata {
          + generation       = (known after apply)
          + labels           = {
              + "app.kubernetes.io/managed-by" = "opentofu"
              + "environment"                  = "prod"
            }
          + name             = "api-env"
          + namespace        = "project-prod"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }
    }

  # module.app_env.kubernetes_config_map_v1.this will be created
  + resource "kubernetes_config_map_v1" "this" {
      + data = {
          + "ENVIRONMENT" = "prod"
          + "TIER"        = "production"
        }
      + id   = (known after apply)

      + metadata {
          + generation       = (known after apply)
          + labels           = {
              + "app.kubernetes.io/managed-by" = "opentofu"
              + "environment"                  = "prod"
            }
          + name             = "app-env"
          + namespace        = "project-prod"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }
    }

  # module.app_env.kubernetes_secret_v1.this will be created
  + resource "kubernetes_secret_v1" "this" {
      + binary_data_wo                 = (write-only attribute)
      + data                           = (sensitive value)
      + data_wo                        = (write-only attribute)
      + id                             = (known after apply)
      + type                           = "Opaque"
      + wait_for_service_account_token = true

      + metadata {
          + generation       = (known after apply)
          + labels           = {
              + "app.kubernetes.io/managed-by" = "opentofu"
              + "environment"                  = "prod"
            }
          + name             = "app-env"
          + namespace        = "project-prod"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }
    }

Plan: 7 to add, 0 to change, 0 to destroy.

Changes to Outputs:
  + namespace            = "project-prod"
  + settings_config_maps = [
      + "app-env",
      + "api-env",
    ]

─────────────────────────────────────────────────────────────────────────────

Saved the plan to: tfplan

To perform exactly these actions, run the following command to apply:
    tofu apply "tfplan"
PLAN EXITED 2, CHANGES DETECTED
kubernetes_namespace_v1.env: Creating...
kubernetes_namespace_v1.env: Creation complete after 0s [id=project-prod]
kubernetes_limit_range_v1.env: Creating...
module.api_env.kubernetes_config_map_v1.this: Creating...
kubernetes_resource_quota_v1.env: Creating...
module.app_env.kubernetes_secret_v1.this: Creating...
module.api_env.kubernetes_secret_v1.this: Creating...
module.app_env.kubernetes_config_map_v1.this: Creating...
module.api_env.kubernetes_config_map_v1.this: Creation complete after 0s [id=project-prod/api-env]
module.app_env.kubernetes_secret_v1.this: Creation complete after 0s [id=project-prod/app-env]
kubernetes_resource_quota_v1.env: Creation complete after 0s [id=project-prod/project-quota]
kubernetes_limit_range_v1.env: Creation complete after 0s [id=project-prod/project-limits]
module.api_env.kubernetes_secret_v1.this: Creation complete after 0s [id=project-prod/api-env]
module.app_env.kubernetes_config_map_v1.this: Creation complete after 0s [id=project-prod/app-env]

Apply complete! Resources: 7 added, 0 changed, 0 destroyed.

Outputs:

namespace = "project-prod"
settings_config_maps = [
  "app-env",
  "api-env",
]
no k8s/overlays/prod yet, so the overlay step is skipped

[exit 0]

### 3
$ kubectl get secret -n default -l tfstateSecretSuffix=project
NAME                      TYPE     DATA   AGE
tfstate-default-project   Opaque   1      26h
tfstate-dev-project       Opaque   1      13s
tfstate-prod-project      Opaque   1      6s
tfstate-staging-project   Opaque   1      8s

[exit 0]

### 3
$ kubectl describe namespace project-dev project-staging project-prod
Name:         project-dev
Labels:       app.kubernetes.io/managed-by=opentofu
              environment=dev
              kubernetes.io/metadata.name=project-dev
              pod-security.kubernetes.io/enforce=baseline
              tier=development
Annotations:  <none>
Status:       Active

Resource Quotas
  Name:     project-quota
  Resource  Used  Hard
  --------  ---   ---
  pods      0     20

Resource Limits
 Type       Resource  Min  Max  Default Request  Default Limit  Max Limit/Request Ratio
 ----       --------  ---  ---  ---------------  -------------  -----------------------
 Container  cpu       -    -    50m              200m           -
 Container  memory    -    -    64Mi             256Mi          -


Name:         project-staging
Labels:       app.kubernetes.io/managed-by=opentofu
              environment=staging
              kubernetes.io/metadata.name=project-staging
              pod-security.kubernetes.io/enforce=baseline
              tier=pre-production
Annotations:  <none>
Status:       Active

Resource Quotas
  Name:     project-quota
  Resource  Used  Hard
  --------  ---   ---
  pods      0     30

Resource Limits
 Type       Resource  Min  Max  Default Request  Default Limit  Max Limit/Request Ratio
 ----       --------  ---  ---  ---------------  -------------  -----------------------
 Container  cpu       -    -    50m              300m           -
 Container  memory    -    -    64Mi             256Mi          -


Name:         project-prod
Labels:       app.kubernetes.io/managed-by=opentofu
              environment=prod
              kubernetes.io/metadata.name=project-prod
              pod-security.kubernetes.io/enforce=baseline
              tier=production
Annotations:  <none>
Status:       Active

Resource Quotas
  Name:     project-quota
  Resource  Used  Hard
  --------  ---   ---
  pods      0     50

Resource Limits
 Type       Resource  Min  Max  Default Request  Default Limit  Max Limit/Request Ratio
 ----       --------  ---  ---  ---------------  -------------  -----------------------
 Container  cpu       -    -    50m              500m           -
 Container  memory    -    -    64Mi             256Mi          -

[exit 0]

### 3
$ tofu -chdir=terraform/stacks/app workspace list
  default
  dev
* prod
  staging


[exit 0]

### 3
$ kubectl get namespace -l app.kubernetes.io/managed-by=opentofu
NAME              STATUS   AGE
project-default   Active   27h
project-dev       Active   20s
project-prod      Active   13s
project-staging   Active   16s

[exit 0]

### 3
$ kubectl get secret\,lease -n default -l tfstateSecretSuffix=project
NAME                             TYPE     DATA   AGE
secret/tfstate-default-project   Opaque   1      26h
secret/tfstate-dev-project       Opaque   1      25s
secret/tfstate-prod-project      Opaque   1      18s
secret/tfstate-staging-project   Opaque   1      20s

NAME                                                     HOLDER   AGE
lease.coordination.k8s.io/lock-tfstate-default-project            26h
lease.coordination.k8s.io/lock-tfstate-dev-project                25s
lease.coordination.k8s.io/lock-tfstate-prod-project               18s
lease.coordination.k8s.io/lock-tfstate-staging-project            20s

[exit 0]
