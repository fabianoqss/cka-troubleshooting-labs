#!/usr/bin/env bash
set -euo pipefail

kubectl create namespace monitoring --dry-run=client -o yaml | kubectl label --local -f - "$SCENARIO_LABEL=$SCENARIO_ID" -o yaml | kubectl apply -f -

kubectl apply -f - <<EOF
apiVersion: v1
kind: ServiceAccount
metadata:
  name: pod-reader
  namespace: monitoring
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: pod-reader
  namespace: monitoring
rules:
  - apiGroups: [""]
    resources: ["pods"]
    verbs: ["get", "watch"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: pod-reader
  namespace: monitoring
subjects:
  - kind: ServiceAccount
    name: pod-reader
    namespace: monitoring
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: pod-reader
EOF

for _ in $(seq 1 30); do
  if [[ "$(kubectl auth can-i get pods -n monitoring --as=system:serviceaccount:monitoring:pod-reader 2>/dev/null || true)" == "yes" ]] && \
     [[ "$(kubectl auth can-i list pods -n monitoring --as=system:serviceaccount:monitoring:pod-reader 2>/dev/null || true)" == "no" ]]; then
    exit 0
  fi
  sleep 1
done

echo "Timed out waiting for RBAC state" >&2
exit 1
