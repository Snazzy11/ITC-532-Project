# ITC 532 Project: Campus Club Directory

Campus Club Directory helps students at one campus find clubs and join them. A student can browse the directory a page at a time, sign up for a club, and send a membership request. The people who run the directory get a single list of registered users that stays fast when everyone shows up at once, which happens at the start of each semester. It is built for a single campus, where traffic is small most of the year and comes in short bursts.

## Technology stack

| Layer | Technology |
|---|---|
| Services | Python 3.14, FastAPI 0.143, Uvicorn 0.54, Pydantic 2.14 |
| Database | PostgreSQL 18.6 (`postgres:18.6-alpine`), a StatefulSet with a 500Mi PersistentVolumeClaim |
| Cache | Valkey 9.1.2 (`valkey/valkey:9.1.2-alpine`) |
| Container images | Docker multi-stage builds on `python:3.14.8-slim`, tagged `v1` |
| Orchestration | Kubernetes (k3s in Rancher Desktop) with Kustomize overlays `dev`, `staging` and `prod` |
| Ingress | Traefik, bundled with k3s |
| Infrastructure as code | OpenTofu (1.10 or newer), `hashicorp/kubernetes` provider 3.3.0, state in the Kubernetes backend |
| Deployment | `scripts/deploy.sh <environment>` and `scripts/deploy.sh teardown <environment>` |
| Security | Pod Security Admission `restricted`, default-deny NetworkPolicies, non-root containers, `scripts/verify.sh` |
| Monitoring | kube-prometheus-stack (Prometheus and Alertmanager), alert rules in `k8s/observability/alert-rules.yaml` |

## Quick start

Follow `RUNBOOK.md`. It lists the prerequisites, builds the images, deploys `prod`, sends example requests and tears everything down. In short:

```bash
docker build -t project/api:v1 services/api
docker build -t project/directory:v1 services/directory
docker build -t project/membership:v1 services/membership
docker build -t project/firstservice:v1 services/firstservice
./scripts/deploy.sh prod
./scripts/verify.sh project-prod
./scripts/deploy.sh teardown prod
```

The system design is in `docs/ARCHITECTURE.md`. Alerts and rollback are in `docs/OPERATIONS.md`.

## Who built it

| Member | Role | Services owned |
|---|---|---|
| Parker Scott | Cache, the directory service, shared documentation | `cache`, `directory` |
| Devon Burton (devBurton) | API, the membership service and its check Job, Module 7 security hardening | `api`, `membership` |
| Douglas Varney (dmacv3) | Ingress (formerly the proxy), database, first service | Ingress, `db`, `firstservice` |

Each owner wrote their service's manifests, overlay patches and runbook lines. The git history shows who wrote what.

## Delivered

This is checked against the application the Module 1 Project Step defined and the services table we kept in this README in Module 2.

- **The application:** delivered. A campus club directory, built by a team of three, that `./scripts/deploy.sh prod` starts on an empty cluster with one command.
- **`proxy`:** the Traefik Ingress replaced the nginx proxy in the Module 3 Project Step. It routes `/memberships` to `membership`, `/compute` and `/orders` to `directory`, `/echo` to `firstservice`, and everything else to `api`.
- **`api`:** delivered. It serves `GET /`, `GET /health`, `GET /whoami`, `GET /users`, `POST /users` and `GET /stats` as 3 stateless replicas.
- **`db`:** delivered. It is a PostgreSQL StatefulSet with a PersistentVolumeClaim that keeps `api`'s records across a Pod restart (`evidence/step4-parker.md`).
- **`cache`:** delivered. Valkey caches `api`'s user list for 30 seconds and counts hits per replica.
- **`directory`:** delivered. It serves `GET /compute/{n}` and `POST /orders`, the paths the Module 2 table gave it.
- **`membership`:** delivered. It serves `POST /memberships`, and its check Job confirms it is healthy after every deploy.
- **`firstservice`:** delivered. It serves `POST /echo`, the path the Ingress gives it. The Module 2 table left its route to its owner.
- No endpoint changed from that table, so there is no ADR-004.
- Service owners: `cache` and `directory`, Parker Scott. `api` and `membership`, Devon Burton. The Ingress, `db` and `firstservice`, Douglas Varney.
- Last clean-machine test, one line per member:
  - **Parker Scott**, 15 December 2026, at commit `82baba5`. I followed the steps in `RUNBOOK.md` from a freshly made clone, only after I removed every image. There were no errors or breaks I can recall. `deploy.sh` rejected the `qa` and `rollback`, successfully deployed `prod`, and every workload rolled out well. The `verify.sh` script passed all six checks. When I scaled `cache` to zero, `GET /users` returned a `500` as expected, and it returned `200` after recovering without restarting. The log is `evidence/final-Parker-Scott.md`.
  - **Devon Burton**, 15 December 2026, commit `6a9a9fe`. In my automated test run, `deploy.sh` rejected both `qa` and `rollback prod` with exit code 1. The membership job did all six checks and passed. I got a `500` on `GET /users` while Valkey was down and again on the first try after it came back up. The next request returned `200`. None of the three API pods restarted. Teardown removed all seven OpenTofu resources.
  - **Douglas Varney**: [DOUG: date, commit, what broke and how it was fixed or "nothing broke", any `FAIL` line, log file name]

Evidence from earlier steps: data surviving a `db-0` restart is in `evidence/step4-parker.md`. The monitoring queries and the firing alert are in `evidence/step7-parker.md`.

## Simulation boundary

| What the local environment cannot show | Where the course covers it |
|---|---|
| Cross-region latency | Module 4, multi-cluster design: what crosses between two regions, and how the delay affects it |
| Egress cost | Module 6, the cost of this workload on two real providers, with egress |
| Provider identity and access management | Module 6, the portability problem: one kubeconfig, and so one identity, reaches every provider |
| Surviving a node or region failure | Module 4, multi-cluster design: what a node, a region or a control plane failure loses |

## Running with Docker Compose (development)

The Compose stack in `compose/` is the Module 2 version. It runs `api`, `db`, `cache`, `directory`, `membership` and an nginx proxy on port 8080. It is kept for local development and is not the delivered system.

```bash
cp compose/.env.example compose/.env
cd compose
docker compose up -d --build --wait
```
