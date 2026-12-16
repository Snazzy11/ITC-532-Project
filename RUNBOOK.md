# Runbook: Campus Club Directory

These steps deploy the whole system to a local k3s cluster from a fresh copy of this repository, exercise it, and tear it down. Run every command from the repository root, the folder that holds this file.

Service owners: `cache` and `directory` belong to Parker Scott, `api` and `membership` to Devon Burton (devBurton), and the Ingress (which replaced the proxy), `db` and `firstservice` to Douglas Varney (dmacv3).

## Prerequisites

- **Rancher Desktop** with Kubernetes enabled, the `dockerd (moby)` container engine, and the `rancher-desktop` kubectl context. Give it 6 GB of memory and 2 CPUs:

  ```bash
  rdctl set --virtual-machine.memory-in-gb 6 --virtual-machine.number-cpus 2
  ```

  Rancher Desktop restarts. When it is back, check the size:

  ```bash
  kubectl get node -o jsonpath='{.items[0].status.capacity.cpu}{" cpu\n"}{.items[0].status.capacity.memory}{" memory\n"}'
  ```

  Expected: `2 cpu` and a memory figure near `6000000Ki`. If it still shows `4 cpu`, wait a few seconds and run it again.

- **Free disk space:** at least 1.5 GB. Measured after `docker builder prune -af` and the four builds:
  - The four service images take about 0.3 GB together. `project/api:v1` is 283 MB. `directory`, `membership` and `firstservice` are 251 MB each, but they share the same `python:3.14.8-slim` base and the same installed packages, so that 251 MB counts once. `api` adds about 32 MB for its own packages.
  - The build cache (`Build Cache` line of `docker system df`) takes 357 MB.
  - The public images the cluster pulls take about 0.5 GB: `postgres:18.6-alpine` 434 MB, `valkey/valkey:9.1.2-alpine` 67 MB and `busybox:1.38.0` 7 MB.
  - That is about 1.2 GB in all, and 1.5 GB leaves some room.
- **OpenTofu** command-line tool, version 1.10 or newer (the stack's `required_version`). Tested with OpenTofu v1.13.11. Check yours:

  ```bash
  tofu version
  ```

- A network connection. The image builds download Python packages, and `tofu init` downloads the `hashicorp/kubernetes` 3.3.0 provider.

## Start

### 1. Build the four service images

There is no registry. The `prod` overlay runs these exact tags, so build each one locally:

```bash
docker build -t project/api:v1 services/api
docker build -t project/directory:v1 services/directory
docker build -t project/membership:v1 services/membership
docker build -t project/firstservice:v1 services/firstservice
```

Each build ends with a line like `naming to docker.io/project/api:v1 done`. Check that all four are there:

```bash
docker images 'project/*'
```

Expected: four rows, `project/api`, `project/directory`, `project/membership` and `project/firstservice`, each with the tag `v1`.

`postgres:18.6-alpine`, `valkey/valkey:9.1.2-alpine` and `busybox:1.38.0` are public images. The cluster pulls them on first deploy.

### 2. Deploy `prod`

```bash
./scripts/deploy.sh prod
```

The script runs OpenTofu first. It creates the `project-prod` namespace with its ResourceQuota, LimitRange and settings ConfigMaps, then applies the Kustomize overlay `k8s/overlays/prod`. Expect, in order:

- `OpenTofu has been successfully initialized!`
- `PLAN EXITED 2, CHANGES DETECTED` on a clean cluster (or `PLAN EXITED 0, NO CHANGES FOR prod` if the namespace already exists)
- `Apply complete! Resources: 7 added, 0 changed, 0 destroyed.`
- A list of `... created` lines: `configmap/api-config`, `secret/db-credentials`, the Services, `deployment.apps/api`, `cache`, `directory`, `firstservice`, `membership`, `statefulset.apps/db`, `horizontalpodautoscaler.autoscaling/membership`, `job.batch/membership-check`, `ingress.networking.k8s.io/project-ingress` and the NetworkPolicies.

### 3. Wait for every workload

`deploy.sh` can return before the Pods are running. Wait for every Deployment and StatefulSet, then for the check Job:

```bash
for d in $(kubectl -n project-prod get deploy,statefulset -o name); do
  kubectl -n project-prod rollout status "$d" --timeout=180s
done
kubectl -n project-prod wait --for=condition=Complete job --all --timeout=180s
```

Expected: a `successfully rolled out` line for each of `api`, `cache`, `directory`, `firstservice`, `membership` and `db`, then `job.batch/membership-check condition met`.

A line that starts with `error: timed out waiting for the condition` means a workload did not start, or the Job did not finish. The loop still goes on and ends without an error, so read its output. Then run `kubectl -n project-prod get events` to find out why. Ten minutes after the Job finishes it deletes itself, so a later run of the `wait` line prints `error: no matching resources found`. That is harmless.

### 4. Check the security settings

```bash
./scripts/verify.sh project-prod
```

Expected, and exit code 0:

```text
PASS   1  kubectl can read namespace project-prod and its pods
PASS   2  no privileged containers
PASS   3  privilege escalation disabled on every container
PASS   4  every container has a memory limit
PASS   5  NetworkPolicy present in project-prod
PASS   6  Pod Security Admission enforces restricted
```

## Exercise it

Every request goes through the Traefik Ingress on port 80. The Ingress matches on the host name, so read it first:

```bash
HOST=$(kubectl -n project-prod get ingress -o jsonpath='{.items[0].spec.rules[0].host}')
echo "$HOST"
```

Expected: `prod.project.itc532.test`.

**1. Add a user** (`api`, which writes to `db` and clears `cache`):

```bash
curl -s -i -H "Host: $HOST" -H 'Content-Type: application/json' \
  -d '{"name":"Ada Lovelace","email":"ada@example.edu"}' http://localhost/users
```

Expected: `HTTP/1.1 201 Created` and `{"id":1,"name":"Ada Lovelace","email":"ada@example.edu"}`. If you run it a second time, you get `409 Conflict` with `{"detail":"email already exists"}`.

**2. List users twice** (`api` → `db`, then `api` → `cache`). This request passes through two services:

```bash
curl -s -H "Host: $HOST" http://localhost/users
curl -s -H "Host: $HOST" http://localhost/users
```

Expected: the first returns `"source":"database"`, and the second, within 30 seconds, returns `"source":"cache"`. Both list Ada, and `served_by` names the `api` Pod that answered.

**3. Request a club membership** (`membership`):

```bash
curl -s -i -H "Host: $HOST" -H 'Content-Type: application/json' \
  -d '{"club_id":532,"student_name":"Example Student","student_email":"student@example.test"}' \
  http://localhost/memberships
```

Expected: `HTTP/1.1 201 Created` and the same three fields sent back.

**4. Work out directory pages** (`directory`) and echo a message (`firstservice`):

```bash
curl -s -H "Host: $HOST" http://localhost/compute/42
curl -s -H "Host: $HOST" -H 'Content-Type: application/json' -d '{"message":"hello"}' http://localhost/echo
```

Expected: `{"clubs":42,"per_page":10,"pages":5}` from `directory`, then `{"you_sent":"hello","length":5}` from `firstservice`.

## Stop and clean up

```bash
./scripts/deploy.sh teardown prod
```

It deletes the overlay's objects, then `tofu destroy` removes the namespace. Expected: `Destroy complete! Resources: 7 destroyed.` and `teardown of prod complete`.

To remove the OpenTofu workspace, its state, the saved plan and the provider cache too:

```bash
tofu -chdir=terraform/stacks/app workspace select default
tofu -chdir=terraform/stacks/app workspace delete prod
kubectl delete secret,lease -n default -l tfstateSecretSuffix=project
rm -rf terraform/stacks/app/.terraform terraform/stacks/app/tfplan
```

A clean cluster then looks like this:

```bash
kubectl get ns
kubectl get secret,lease -n default
kubectl get pods -A
```

`kubectl get ns` lists only `default`, `kube-node-lease`, `kube-public` and `kube-system`. The second command prints `No resources found in default namespace.` `kubectl get pods -A` lists Pods in `kube-system` only.

To remove the images as well:

```bash
docker rmi project/api:v1 project/directory:v1 project/membership:v1 project/firstservice:v1
```

## Known issues

- **The first build is slow.** With an empty build cache, each image downloads its Python packages again. On the test machine, the four builds took about 21 seconds with an empty build cache, because the Python base image was already downloaded. On a machine that has never pulled `python:3.14.8-slim`, the first build also downloads it, which takes longer on a slow connection.
- **`cache` is a single point of failure for `GET /users`.** While `cache` is down, `GET /users` returns `500 Internal Server Error`. For the first request or two after `cache` comes back, it can still return `500` while `api` reconnects. Send it again.
- **The cache is not durable.** `cache` keeps its data in an `emptyDir`, so a restarted `cache` Pod starts empty. This is by design, because `db` holds the real data.
- **The alerts watch `project-dev` only.** `ApiUnavailable` and `MembershipUnavailable` in `k8s/observability/alert-rules.yaml` match `namespace="project-dev"`, and the monitoring stack is not part of `deploy.sh`. See `docs/OPERATIONS.md`.
- **`api` reports `"environment":"development"` in `prod`.** The `api-config` ConfigMap in `k8s/base` sets `ENVIRONMENT`, and no overlay changes it.
- **`GET /directory/status` is not reachable through the Ingress.** `directory` serves it, but the Ingress has no `/directory` rule, so the request goes to `api` and returns `404`.
- `deploy.sh` needs the `rancher-desktop` kubectl context. The OpenTofu backend and provider are pinned to it in `terraform/stacks/app`.
