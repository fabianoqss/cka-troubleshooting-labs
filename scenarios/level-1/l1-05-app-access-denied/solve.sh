#!/usr/bin/env bash
set -euo pipefail

kubectl patch role pod-reader -n monitoring --type=json -p '[{"op":"replace","path":"/rules/0/verbs","value":["get","list","watch"]}]'

for _ in $(seq 1 30); do
  if kubectl auth can-i list pods -n monitoring --as=system:serviceaccount:monitoring:pod-reader >/dev/null 2>&1; then
    exit 0
  fi
  sleep 1
done

echo "Timed out waiting for RBAC permission" >&2
exit 1
