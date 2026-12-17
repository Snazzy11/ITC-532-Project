
### 2.2
$ git log -1 --oneline
6a9a9fe parker final commits

[exit 0]

### 2.2
$ ./scripts/deploy.sh qa
usage: ./scripts/deploy.sh <dev|staging|prod>
       ./scripts/deploy.sh teardown <dev|staging|prod>

[exit 1]

### 2.2
$ ./scripts/deploy.sh rollback prod
usage: ./scripts/deploy.sh <dev|staging|prod>
       ./scripts/deploy.sh teardown <dev|staging|prod>

[exit 1]

### 2.2
$ ./scripts/deploy.sh prod

Initializing the backend...

Successfully configured the backend "kubernetes"! OpenTofu will automatically
use this backend unless the backend configuration changes.
Initializing modules...
- api_env in ../../modules/settings
- app_env in ../../modules/settings

Initializing provider plugins...
- Reusing previous version of hashicorp/kubernetes from the dependency lock file
- Installing hashicorp/kubernetes v3.3.0...
- Installed hashicorp/kubernetes v3.3.0 (signed, key ID 0C0AF313E5FD9F80)

Providers are signed by their developers.
If you'd like to know more about provider signing, you can read about it here:
https://opentofu.org/docs/cli/plugins/signing/

OpenTofu has been successfully initialized!

You may now begin working with OpenTofu. Try running "tofu plan" to see
any changes that are required for your infrastructure. All OpenTofu commands
should now work.

If you ever set or change modules or backend configuration for OpenTofu,
rerun this command to reinitialize your working directory. If you forget, other
commands will detect it and remind you to do so if necessary.
Switched to workspace "prod".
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
              + "pod-security.kubernetes.io/enforce" = "restricted"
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
module.app_env.kubernetes_secret_v1.this: Creating...
kubernetes_limit_range_v1.env: Creating...
module.app_env.kubernetes_config_map_v1.this: Creating...
kubernetes_resource_quota_v1.env: Creating...
module.api_env.kubernetes_config_map_v1.this: Creating...
module.api_env.kubernetes_secret_v1.this: Creating...
module.api_env.kubernetes_secret_v1.this: Creation complete after 0s [id=project-prod/api-env]
module.app_env.kubernetes_config_map_v1.this: Creation complete after 0s [id=project-prod/app-env]
module.app_env.kubernetes_secret_v1.this: Creation complete after 0s [id=project-prod/app-env]
kubernetes_limit_range_v1.env: Creation complete after 0s [id=project-prod/project-limits]
module.api_env.kubernetes_config_map_v1.this: Creation complete after 0s [id=project-prod/api-env]
kubernetes_resource_quota_v1.env: Creation complete after 0s [id=project-prod/project-quota]

Apply complete! Resources: 7 added, 0 changed, 0 destroyed.

Outputs:

namespace = "project-prod"
settings_config_maps = [
  "app-env",
  "api-env",
]
configmap/api-config created
secret/db-credentials created
service/api created
service/cache created
service/db created
service/db-headless created
service/directory created
service/firstservice created
service/membership created
deployment.apps/api created
deployment.apps/cache created
deployment.apps/directory created
deployment.apps/firstservice created
deployment.apps/membership created
statefulset.apps/db created
horizontalpodautoscaler.autoscaling/membership created
job.batch/membership-check created
ingress.networking.k8s.io/project-ingress created
networkpolicy.networking.k8s.io/allow-dns created
networkpolicy.networking.k8s.io/allow-monitoring created
networkpolicy.networking.k8s.io/api created
networkpolicy.networking.k8s.io/cache created
networkpolicy.networking.k8s.io/db created
networkpolicy.networking.k8s.io/default-deny-all created
networkpolicy.networking.k8s.io/directory created
networkpolicy.networking.k8s.io/firstservice created
networkpolicy.networking.k8s.io/membership created
networkpolicy.networking.k8s.io/membership-check created

[exit 0]

### 2.2
$ sh -c $'for d in $(kubectl -n project-prod get deploy,statefulset -o name); do\n  kubectl -n project-prod rollout status "$d" --timeout=180s; done'
Waiting for deployment "api" rollout to finish: 0 of 3 updated replicas are available...
Waiting for deployment "api" rollout to finish: 1 of 3 updated replicas are available...
Waiting for deployment "api" rollout to finish: 2 of 3 updated replicas are available...
deployment "api" successfully rolled out
deployment "cache" successfully rolled out
deployment "directory" successfully rolled out
deployment "firstservice" successfully rolled out
deployment "membership" successfully rolled out
partitioned roll out complete: 1 new pods have been updated...

[exit 0]

### 2.2
$ kubectl -n project-prod wait --for=condition=Complete job --all --timeout=180s
job.batch/membership-check condition met

[exit 0]

### 2.2
$ ./scripts/verify.sh project-prod
PASS   1  kubectl can read namespace project-prod and its pods
PASS   2  no privileged containers
PASS   3  privilege escalation disabled on every container
PASS   4  every container has a memory limit
PASS   5  NetworkPolicy present in project-prod
PASS   6  Pod Security Admission enforces restricted

[exit 0]

### 2.2
$ kubectl -n project-prod scale deployment/cache --replicas=0
deployment.apps/cache scaled

[exit 0]

### 2.2
$ kubectl -n project-prod wait --for=delete pod -l app=cache --timeout=60s
pod/cache-c549c6f5-fwmjr condition met

[exit 0]

### 2.2
$ curl -s -i -H Host:\ prod.project.itc532.test http://localhost/users
HTTP/1.1 500 Internal Server Error
Content-Length: 21
Content-Type: text/plain; charset=utf-8
Date: Thu, 17 Dec 2026 03:14:43 GMT
Server: uvicorn

Internal Server Error
[exit 0]

### 2.2
$ curl -s -i -H Host:\ prod.project.itc532.test http://localhost/users
HTTP/1.1 500 Internal Server Error
Content-Length: 21
Content-Type: text/plain; charset=utf-8
Date: Thu, 17 Dec 2026 03:14:58 GMT
Server: uvicorn

Internal Server Error
[exit 0]

### 2.2
$ sh -c kubectl\ -n\ project-prod\ logs\ -l\ app=api\ --tail=-1\ \|\ grep\ \"\ 500\ \"
INFO:     10.42.0.110:54178 - "GET /users HTTP/1.1" 500 Internal Server Error
INFO:     10.42.0.110:34322 - "GET /users HTTP/1.1" 500 Internal Server Error

[exit 0]

### 2.2
$ kubectl -n project-prod scale deployment/cache --replicas=1
deployment.apps/cache scaled

[exit 0]

### 2.2
$ kubectl -n project-prod rollout status deployment/cache --timeout=120s
Waiting for deployment "cache" rollout to finish: 0 of 1 updated replicas are available...
deployment "cache" successfully rolled out

[exit 0]

### 2.2
$ curl -s -i -H Host:\ prod.project.itc532.test http://localhost/users
HTTP/1.1 500 Internal Server Error
Content-Length: 21
Content-Type: text/plain; charset=utf-8
Date: Thu, 17 Dec 2026 03:15:28 GMT
Server: uvicorn

Internal Server Error
[exit 0]

### 2.2
$ curl -s -i -H Host:\ prod.project.itc532.test http://localhost/users
HTTP/1.1 200 OK
Content-Length: 130
Content-Type: application/json
Date: Thu, 17 Dec 2026 03:15:42 GMT
Server: uvicorn

{"source":"database","served_by":"api-5bbcf567fb-kq8zj:758d7d","users":[{"id":1,"name":"Ada Lovelace","email":"ada@example.edu"}]}
[exit 0]

### 2.2
$ ./scripts/deploy.sh teardown prod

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
configmap "api-config" deleted from project-prod namespace
secret "db-credentials" deleted from project-prod namespace
service "api" deleted from project-prod namespace
service "cache" deleted from project-prod namespace
service "db" deleted from project-prod namespace
service "db-headless" deleted from project-prod namespace
service "directory" deleted from project-prod namespace
service "firstservice" deleted from project-prod namespace
service "membership" deleted from project-prod namespace
deployment.apps "api" deleted from project-prod namespace
deployment.apps "cache" deleted from project-prod namespace
deployment.apps "directory" deleted from project-prod namespace
deployment.apps "firstservice" deleted from project-prod namespace
deployment.apps "membership" deleted from project-prod namespace
statefulset.apps "db" deleted from project-prod namespace
horizontalpodautoscaler.autoscaling "membership" deleted from project-prod namespace
job.batch "membership-check" deleted from project-prod namespace
ingress.networking.k8s.io "project-ingress" deleted from project-prod namespace
networkpolicy.networking.k8s.io "allow-dns" deleted from project-prod namespace
networkpolicy.networking.k8s.io "allow-monitoring" deleted from project-prod namespace
networkpolicy.networking.k8s.io "api" deleted from project-prod namespace
networkpolicy.networking.k8s.io "cache" deleted from project-prod namespace
networkpolicy.networking.k8s.io "db" deleted from project-prod namespace
networkpolicy.networking.k8s.io "default-deny-all" deleted from project-prod namespace
networkpolicy.networking.k8s.io "directory" deleted from project-prod namespace
networkpolicy.networking.k8s.io "firstservice" deleted from project-prod namespace
networkpolicy.networking.k8s.io "membership" deleted from project-prod namespace
networkpolicy.networking.k8s.io "membership-check" deleted from project-prod namespace
kubernetes_namespace_v1.env: Refreshing state... [id=project-prod]
module.app_env.kubernetes_secret_v1.this: Refreshing state... [id=project-prod/app-env]
module.api_env.kubernetes_secret_v1.this: Refreshing state... [id=project-prod/api-env]
kubernetes_limit_range_v1.env: Refreshing state... [id=project-prod/project-limits]
module.app_env.kubernetes_config_map_v1.this: Refreshing state... [id=project-prod/app-env]
module.api_env.kubernetes_config_map_v1.this: Refreshing state... [id=project-prod/api-env]
kubernetes_resource_quota_v1.env: Refreshing state... [id=project-prod/project-quota]

OpenTofu used the selected providers to generate the following execution
plan. Resource actions are indicated with the following symbols:
  - destroy

OpenTofu will perform the following actions:

  # kubernetes_limit_range_v1.env will be destroyed
  - resource "kubernetes_limit_range_v1" "env" {
      - id = "project-prod/project-limits" -> null

      - metadata {
          - annotations      = {} -> null
          - generation       = 0 -> null
          - labels           = {
              - "app.kubernetes.io/managed-by" = "opentofu"
              - "environment"                  = "prod"
            } -> null
          - name             = "project-limits" -> null
          - namespace        = "project-prod" -> null
          - resource_version = "584273" -> null
          - uid              = "3fb2e381-e81c-4811-a0dc-240a0f18d54c" -> null
        }

      - spec {
          - limit {
              - default                 = {
                  - "cpu"    = "500m"
                  - "memory" = "256Mi"
                } -> null
              - default_request         = {
                  - "cpu"    = "50m"
                  - "memory" = "64Mi"
                } -> null
              - max                     = {} -> null
              - max_limit_request_ratio = {} -> null
              - min                     = {} -> null
              - type                    = "Container" -> null
            }
        }
    }

  # kubernetes_namespace_v1.env will be destroyed
  - resource "kubernetes_namespace_v1" "env" {
      - id                               = "project-prod" -> null
      - wait_for_default_service_account = false -> null

      - metadata {
          - generation       = 0 -> null
          - labels           = {
              - "app.kubernetes.io/managed-by"       = "opentofu"
              - "environment"                        = "prod"
              - "pod-security.kubernetes.io/enforce" = "restricted"
              - "tier"                               = "production"
            } -> null
          - name             = "project-prod" -> null
          - resource_version = "584268" -> null
          - uid              = "2aba79a3-d2d4-4545-954e-e5d778fb07ac" -> null
        }
    }

  # kubernetes_resource_quota_v1.env will be destroyed
  - resource "kubernetes_resource_quota_v1" "env" {
      - id = "project-prod/project-quota" -> null

      - metadata {
          - annotations      = {} -> null
          - generation       = 0 -> null
          - labels           = {
              - "app.kubernetes.io/managed-by" = "opentofu"
              - "environment"                  = "prod"
            } -> null
          - name             = "project-quota" -> null
          - namespace        = "project-prod" -> null
          - resource_version = "587234" -> null
          - uid              = "2bee1acf-4ab8-49f6-a480-de8fac5b66dc" -> null
        }

      - spec {
          - hard   = {
              - "pods" = "50"
            } -> null
          - scopes = [] -> null
        }
    }

  # module.api_env.kubernetes_config_map_v1.this will be destroyed
  - resource "kubernetes_config_map_v1" "this" {
      - binary_data = {} -> null
      - data        = {
          - "SERVICE" = "api"
        } -> null
      - id          = "project-prod/api-env" -> null
      - immutable   = false -> null

      - metadata {
          - annotations      = {} -> null
          - generation       = 0 -> null
          - labels           = {
              - "app.kubernetes.io/managed-by" = "opentofu"
              - "environment"                  = "prod"
            } -> null
          - name             = "api-env" -> null
          - namespace        = "project-prod" -> null
          - resource_version = "584274" -> null
          - uid              = "26d126ef-3ebc-48b9-abb9-710b486be781" -> null
        }
    }

  # module.api_env.kubernetes_secret_v1.this will be destroyed
  - resource "kubernetes_secret_v1" "this" {
      - binary_data_wo                 = (write-only attribute) -> null
      - data                           = (sensitive value) -> null
      - data_wo                        = (write-only attribute) -> null
      - id                             = "project-prod/api-env" -> null
      - immutable                      = false -> null
      - type                           = "Opaque" -> null
      - wait_for_service_account_token = true -> null

      - metadata {
          - annotations      = {} -> null
          - generation       = 0 -> null
          - labels           = {
              - "app.kubernetes.io/managed-by" = "opentofu"
              - "environment"                  = "prod"
            } -> null
          - name             = "api-env" -> null
          - namespace        = "project-prod" -> null
          - resource_version = "584276" -> null
          - uid              = "a822141b-8d65-4806-a101-fc48a56d4467" -> null
        }
    }

  # module.app_env.kubernetes_config_map_v1.this will be destroyed
  - resource "kubernetes_config_map_v1" "this" {
      - binary_data = {} -> null
      - data        = {
          - "ENVIRONMENT" = "prod"
          - "TIER"        = "production"
        } -> null
      - id          = "project-prod/app-env" -> null
      - immutable   = false -> null

      - metadata {
          - annotations      = {} -> null
          - generation       = 0 -> null
          - labels           = {
              - "app.kubernetes.io/managed-by" = "opentofu"
              - "environment"                  = "prod"
            } -> null
          - name             = "app-env" -> null
          - namespace        = "project-prod" -> null
          - resource_version = "584275" -> null
          - uid              = "e8954a8e-e98e-4963-98bc-02f2a4fdc3f6" -> null
        }
    }

  # module.app_env.kubernetes_secret_v1.this will be destroyed
  - resource "kubernetes_secret_v1" "this" {
      - binary_data_wo                 = (write-only attribute) -> null
      - data                           = (sensitive value) -> null
      - data_wo                        = (write-only attribute) -> null
      - id                             = "project-prod/app-env" -> null
      - immutable                      = false -> null
      - type                           = "Opaque" -> null
      - wait_for_service_account_token = true -> null

      - metadata {
          - annotations      = {} -> null
          - generation       = 0 -> null
          - labels           = {
              - "app.kubernetes.io/managed-by" = "opentofu"
              - "environment"                  = "prod"
            } -> null
          - name             = "app-env" -> null
          - namespace        = "project-prod" -> null
          - resource_version = "584272" -> null
          - uid              = "ba791a17-bf72-447c-927e-8072908885c9" -> null
        }
    }

Plan: 0 to add, 0 to change, 7 to destroy.

Changes to Outputs:
  - namespace            = "project-prod" -> null
  - settings_config_maps = [
      - "app-env",
      - "api-env",
    ] -> null
module.app_env.kubernetes_config_map_v1.this: Destroying... [id=project-prod/app-env]
module.api_env.kubernetes_config_map_v1.this: Destroying... [id=project-prod/api-env]
kubernetes_resource_quota_v1.env: Destroying... [id=project-prod/project-quota]
module.app_env.kubernetes_secret_v1.this: Destroying... [id=project-prod/app-env]
module.api_env.kubernetes_secret_v1.this: Destroying... [id=project-prod/api-env]
kubernetes_limit_range_v1.env: Destroying... [id=project-prod/project-limits]
kubernetes_limit_range_v1.env: Destruction complete after 0s
module.api_env.kubernetes_secret_v1.this: Destruction complete after 0s
module.app_env.kubernetes_config_map_v1.this: Destruction complete after 0s
module.api_env.kubernetes_config_map_v1.this: Destruction complete after 0s
module.app_env.kubernetes_secret_v1.this: Destruction complete after 0s
kubernetes_resource_quota_v1.env: Destruction complete after 0s
kubernetes_namespace_v1.env: Destroying... [id=project-prod]
kubernetes_namespace_v1.env: Still destroying... [id=project-prod, 10s elapsed]
kubernetes_namespace_v1.env: Destruction complete after 12s

Destroy complete! Resources: 7 destroyed.
teardown of prod complete

[exit 0]
