#!/usr/bin/env bash
set -u

if [ "$#" -ne 1 ] || [ -z "$1" ]; then
  echo "usage: $0 <namespace>" >&2
  exit 64
fi
ns=$1

stop_checks() {
  echo "ERROR  1  $1 - NO CHECKS WERE RUN"
  exit 70
}

command -v kubectl >/dev/null || stop_checks "kubectl is not on PATH"

label='{.metadata.labels.pod-security\.kubernetes\.io/enforce}'
if ! level=$(kubectl get namespace "$ns" -o jsonpath="$label"); then
  stop_checks "cannot read namespace $ns"
fi

range="{range .items[*].spec['initContainers','containers'][*]}"
fields='{.name}|{.securityContext.privileged}|{.securityContext.allowPrivilegeEscalation}|{.resources.limits.memory}{"\n"}'
if ! containers=$(kubectl -n "$ns" get pods -o jsonpath="$range$fields{end}"); then
  stop_checks "cannot list pods in $ns"
fi
[ -n "$containers" ] || stop_checks "no pods in $ns"

privileged=0
can_escalate=0
no_limit=0
while IFS='|' read -r name privileged_flag escalation memory; do
  [ -n "$name" ] || stop_checks "incomplete pod data in $ns"
  [ "$privileged_flag" = true ] && ((privileged++))
  [ "$escalation" != false ] && ((can_escalate++))
  [ -z "$memory" ] && ((no_limit++))
done <<< "$containers"

echo "PASS   1  kubectl can read namespace $ns and its pods"
failures=0

if [ "$privileged" -gt 0 ]; then
  echo "FAIL   2  $privileged privileged container(s)"
  ((failures++))
else
  echo "PASS   2  no privileged containers"
fi

if [ "$can_escalate" -gt 0 ]; then
  echo "FAIL   3  $can_escalate container(s) missing allowPrivilegeEscalation: false"
  ((failures++))
else
  echo "PASS   3  privilege escalation disabled on every container"
fi

if [ "$no_limit" -gt 0 ]; then
  echo "FAIL   4  $no_limit container(s) missing a memory limit"
  ((failures++))
else
  echo "PASS   4  every container has a memory limit"
fi

if ! policies=$(kubectl -n "$ns" get networkpolicy -o name); then
  echo "ERROR  5  cannot list NetworkPolicies in $ns"
  ((failures++))
elif [ -z "$policies" ]; then
  echo "FAIL   5  no NetworkPolicy in $ns"
  ((failures++))
else
  echo "PASS   5  NetworkPolicy present in $ns"
fi

if [ "$level" = restricted ] || [ "$level" = baseline ]; then
  echo "PASS   6  Pod Security Admission enforces $level"
else
  echo "FAIL   6  no active Pod Security Admission enforcement in $ns (${level:-unset})"
  ((failures++))
fi

exit "$failures"
