#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "usage: $0 <dev|staging|prod>" >&2
  echo "       $0 teardown <dev|staging|prod>" >&2
  exit 1
}

MODE=deploy
if [ "${1:-}" = "teardown" ]; then
  MODE=teardown
  shift
fi

[ "$#" -eq 1 ] || usage
ENVIRONMENT="$1"
case "$ENVIRONMENT" in
  dev|staging|prod) ;;
  *) usage ;;
esac

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OVERLAY_DIR="$ROOT/k8s/overlays/$ENVIRONMENT"
cd "$ROOT/terraform/stacks/app"

# OpenTofu colors its output even into a log file. This keeps your logs plain text.
export TF_CLI_ARGS="-no-color"

# 1. tofu init -input=false, then tofu workspace select -or-create "$ENVIRONMENT".
tofu init -input=false
tofu workspace select -or-create "$ENVIRONMENT"

if [ "$MODE" = "teardown" ]; then
  if [ -d "$OVERLAY_DIR" ]; then
    kubectl delete -k "$OVERLAY_DIR" --ignore-not-found
  fi
  # 2. tofu destroy -auto-approve -input=false, so the teardown asks nothing.
  tofu destroy -auto-approve -input=false
  echo "teardown of $ENVIRONMENT complete"
  exit 0
fi

# 3. fmt -check, then validate.
tofu fmt -check
tofu validate
# 4. plan -detailed-exitcode -out=tfplan, keeping the exit code in PLAN_EXIT,
#    then a case on PLAN_EXIT that prints its own message for 0, 1 and 2.
PLAN_EXIT=0
tofu plan -detailed-exitcode -out=tfplan || PLAN_EXIT=$?

case "$PLAN_EXIT" in
    0)
        echo "PLAN EXITED $PLAN_EXIT, NO CHANGES FOR $ENVIRONMENT" ;;
    1)
        echo "PLAN EXITED $PLAN_EXIT, PLAN FAILED"; exit 1 ;;
    2)
        echo "PLAN EXITED $PLAN_EXIT, CHANGES DETECTED" ;;
esac

# 5. apply tfplan.
tofu apply tfplan
if [ -d "$OVERLAY_DIR" ]; then
  kubectl apply -k "$OVERLAY_DIR"
else
  echo "no overlay at $OVERLAY_DIR, skipping the Kubernetes step"
fi
