#!/usr/bin/env bash
set -euo pipefail

kubectl create namespace analytics --dry-run=client -o yaml |
  kubectl label --local -f - "$SCENARIO_LABEL=$SCENARIO_ID" -o yaml |
  kubectl apply -f -

kubectl apply -f - <<EOF_MANIFEST
apiVersion: apps/v1
kind: Deployment
metadata:
  name: reporting
  namespace: analytics
spec:
  replicas: 3
  selector:
    matchLabels:
      app: reporting
  template:
    metadata:
      labels:
        app: reporting
    spec:
      containers:
      - name: reporting
        image: nginx:1.27
        resources:
          requests:
            memory: 200Gi
EOF_MANIFEST

timeout 120s bash -euo pipefail <<'WAIT'
until [[ $(kubectl -n analytics get pods -l app=reporting \
  -o 'jsonpath={range .items[*]}{.status.phase}/{range .status.conditions[?(@.type=="PodScheduled")]}{.status}/{.reason}{end}{" "}{end}') \
  == "Pending/False/Unschedulable Pending/False/Unschedulable Pending/False/Unschedulable " ]]; do
  sleep 1
done
WAIT
