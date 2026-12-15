# Architecture

The final state of the system, as `./scripts/deploy.sh prod` deploys it to the local k3s cluster in Rancher Desktop.

## System diagram

```mermaid
flowchart LR
    user([User: browser / curl])

    subgraph ks[kube-system]
        traefik[Traefik Ingress<br/>port 80<br/>host prod.project.itc532.test]
    end

    subgraph ns["namespace project-prod (OpenTofu: quota, limits, PSA restricted)"]
        api[api<br/>FastAPI, 3 replicas<br/>port 8000]
        membership[membership<br/>FastAPI, HPA min 3<br/>port 8000]
        directory[directory<br/>FastAPI, 3 replicas<br/>port 8000]
        firstservice[firstservice<br/>FastAPI, 3 replicas<br/>port 8000]
        db[(db<br/>PostgreSQL StatefulSet<br/>port 5432<br/>PVC pgdata 500Mi)]
        cache[(cache<br/>Valkey<br/>port 6379<br/>emptyDir)]
        check[membership-check Job<br/>busybox]
    end

    user -->|HTTP :80| traefik
    traefik -->|"/ (everything else)"| api
    traefik -->|/memberships| membership
    traefik -->|/compute, /orders| directory
    traefik -->|/echo| firstservice
    api -->|SQL :5432| db
    api -->|RESP :6379| cache
    check -->|GET /health| membership
```

Every one the Service is a `ClusterIP`. The only way to read from outside the cluster is by using the Traefik Ingress (`k8s/base/ingress.yaml`). We used this to take the place of the nginx proxy in our Compose. Our NetworkPolicies use default deny of traffic. Then we allow DNS and use Traefik to each HTTP service on port 8000, the `monitoring` namespace to scrape port 8000, `api` to reach `db` on 5432 and `cache` on 6379, and `membership-check` to reach `membership`.

## Services

| Service | Owner | What it does | Endpoints (through the Ingress) | Depends on |
|---|---|---|---|---|
| Ingress (`project-ingress`) | Douglas Varney | Traefik routing that replaced the nginx proxy. It sends each path to its service | `/`, `/memberships`, `/compute`, `/orders`, `/echo` | `api`, `membership`, `directory`, `firstservice` |
| `api` | Devon Burton | Stores and lists users, and caches the user list | `GET /`, `GET /health`, `GET /users`, `POST /users`, `GET /whoami`, `GET /stats` | `db`, `cache` |
| `db` | Douglas Varney | PostgreSQL 18.6. Holds the `users` table that `api` owns | none, port 5432 | its PersistentVolumeClaim `pgdata` |
| `cache` | Parker Scott | Valkey 9.1.2. Caches `api`'s user list for 30 seconds and counts hits per `api` replica | none, port 6379 | nothing |
| `directory` | Parker Scott | Works out how many directory pages a club count fills, and takes club sign-up orders | `GET /compute/{n}`, `POST /orders` | nothing |
| `membership` | Devon Burton | Validates a club membership request and returns it | `POST /memberships` | nothing |
| `firstservice` | Douglas Varney | Echoes a message back | `POST /echo` | nothing |
| `membership-check` (Job) | Devon Burton | After each deploy, checks that `membership` answers `/health` with `"status":"healthy"` | none | `membership` |

## Configuration and secrets at runtime

| What | Where it comes from | Who reads it |
|---|---|---|
| Namespace, ResourceQuota, LimitRange, Pod Security label `restricted` | OpenTofu stack `terraform/stacks/app/main.tf`, one settings entry per workspace (`dev`, `staging`, `prod`) | Kubernetes admission |
| ConfigMaps `app-env` and `api-env` (with placeholder Secrets of the same names) | OpenTofu module `terraform/modules/settings` | Created per environment. No Deployment reads them yet |
| `api-config` ConfigMap: `APP_VERSION`, `ENVIRONMENT`, `CACHE_TTL`, `VALKEY_URL` | `k8s/base/api/configmap.yaml` | `api`, as environment variables (`configMapKeyRef`) |
| `db-credentials` Secret: `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_DB`, `DATABASE_URL` | `k8s/base/db/secret.yaml`. The committed values are placeholders (`change-me`) | `db` (its user, password and database) and `api` (`DATABASE_URL`) |
| Replica counts, image tags, `LOG_LEVEL`, requests and limits per environment | Kustomize patches in `k8s/overlays/<environment>` | each Deployment |
| OpenTofu state | Kubernetes backend: a Secret and a Lease in `default`, labelled `tfstateSecretSuffix=project` | `tofu` in `scripts/deploy.sh` |

We made absolutely sure to not commit any secrets. Before we do any real deployment, we need to replace the placeholder password in `k8s/base/db/secret.yaml` with a Secret created outside the repository.

## Deployment path

`scripts/deploy.sh <environment>` runs `tofu init`, selects (or creates) the workspace, then runs `fmt -check`, `validate`, `plan -detailed-exitcode` and `apply`. After that it runs `kubectl apply -k k8s/overlays/<environment>`. `scripts/deploy.sh teardown <environment>` deletes the overlay, then runs `tofu destroy`. See `RUNBOOK.md`.
