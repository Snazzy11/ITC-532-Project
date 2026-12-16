# Operations

## Alerts

Both alerts are defined in `k8s/observability/alert-rules.yaml`, as a `PrometheusRule` for the kube-prometheus-stack that the Module 7 Project Step installed in the `monitoring` namespace. As written, both watch `project-dev` only. To watch another environment, change the `namespace` in the expression. The monitoring stack is not part of `deploy.sh`.

### `ApiUnavailable` (critical)

Fires when `kube_deployment_status_replicas_available{namespace="project-dev", deployment="api"} < 1` for 1 minute. In other words, no `api` replica is available, and every request to `/`, `/users` and `/health` fails.

First three things to check:

1. **The Deployment and its events.** Look at whether it was scaled to zero, or whether new Pods can't be created, for example because of the ResourceQuota or Pod Security (`FailedCreate`).

   ```bash
   kubectl -n project-dev describe deployment/api
   kubectl -n project-dev get events --sort-by=.lastTimestamp | tail -20
   ```

2. **The Pods' state.** `ImagePullBackOff` means the `project/api` tag the overlay names isn't on the node. Rebuild it as `RUNBOOK.md` Start shows. `CrashLoopBackOff` or a failing startup probe means `api` can't start.

   ```bash
   kubectl -n project-dev get pods -l app=api
   kubectl -n project-dev describe pod -l app=api
   ```

3. **`api`'s log and its dependencies.** `api` retries the database for 30 seconds at start-up, then exits with `database never became reachable`. If you see that, check `db` and `cache`.

   ```bash
   kubectl -n project-dev logs -l app=api --tail=50
   kubectl -n project-dev get pods -l 'app in (db,cache)'
   ```

### `MembershipUnavailable` (critical)

Fires when `kube_deployment_status_replicas_available{namespace="project-dev", deployment="membership"} < 1` for 1 minute, which means `POST /memberships` fails.

First three things to check:

1. **The Deployment, its HPA and its events.** Check whether it was scaled to zero, whether the HPA's minimum changed, or whether Pod creation was refused.

   ```bash
   kubectl -n project-dev describe deployment/membership
   kubectl -n project-dev get hpa membership
   kubectl -n project-dev get events --sort-by=.lastTimestamp | tail -20
   ```

2. **The Pods' state.** Look for `ImagePullBackOff` (rebuild `project/membership` at the overlay's tag) or a crash loop.

   ```bash
   kubectl -n project-dev get pods -l app=membership
   kubectl -n project-dev describe pod -l app=membership
   ```

3. **The log and the check Job.** If `membership-check` never completes, `membership` is not answering `/health`.

   ```bash
   kubectl -n project-dev logs -l app=membership --tail=50
   kubectl -n project-dev get job membership-check
   ```

## Rolling back a bad release

Every release is an image tag that a `k8s/overlays/<environment>` patch names, for example `project/api:v1` in `k8s/overlays/prod/patch-deployment.yaml`. Rolling back means pointing the overlay at the last tag that worked and deploying again.

1. Find the last good tag in the overlay's history:

   ```bash
   git log -p -- k8s/overlays/prod
   ```

2. Make sure that image is on the machine. There is no registry, so if it isn't, rebuild it from the commit that built it:

   ```bash
   docker images 'project/*'
   ```

3. Put the old tag back, either by reverting the commit that changed it (`git revert <commit>`) or by editing the patch. Then deploy:

   ```bash
   ./scripts/deploy.sh prod
   kubectl -n project-prod rollout status deployment/api --timeout=180s
   ```

In an emergency, `kubectl -n project-prod rollout undo deployment/api` returns the Deployment to its previous ReplicaSet in seconds. The next `deploy.sh` re-applies whatever tag the overlay names, though, so fix the overlay right after.
