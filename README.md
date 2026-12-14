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
| Parker Scott | Core platform: data tier, API, shared deployment files | `api`, `db`, `cache`, `directory` |
| Devon Burton (devBurton) | Membership service and its check Job, Module 7 security hardening | `membership` |
| Douglas Varney (dmacv3) | First service | `firstservice` |

Each owner wrote their service's manifests, overlay patches and runbook lines. The git history shows who wrote what.

## Delivered

<!-- Write this after the last clean-machine sitting (Final 2.2). One sentence per Project Plan part. -->

TODO(Parker: one sentence for each part of the Project Plan, item A of the Module 1 write-up, saying whether it was delivered.)

- The nginx proxy from the Compose stack was replaced by the Traefik Ingress in the Module 3 Project Step.
- TODO(Parker: a pointer to `docs/ADR-004.md` only if an endpoint changed from the plan. Otherwise delete this line.)
- Service owners: `api`, `db`, `cache` and `directory`, Parker Scott. `membership`, Devon Burton. `firstservice`, Douglas Varney.
- Last clean-machine test: TODO(each member adds one line about their own last sitting: who ran it, when, what broke and how it was fixed, or that nothing broke. Mention any `FAIL` line from `verify.sh` and why the system was delivered anyway. Logs are in `evidence/final-<git user name>.md`.)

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
