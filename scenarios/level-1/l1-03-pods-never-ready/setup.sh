#!/usr/bin/env bash
set -euo pipefail

kubectl create namespace payments --dry-run=client -o yaml |
  kubectl label --local -f - "$SCENARIO_LABEL=$SCENARIO_ID" -o yaml |
  kubectl apply -f -

kubectl apply -f - <<EOF_MANIFEST
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api
  namespace: payments
spec:
  replicas: 2
  selector:
    matchLabels:
      app: api
  template:
    metadata:
      labels:
        app: api
    spec:
      containers:
      - name: api
        image: nginx:1.27
        ports:
        - name: http
          containerPort: 80
        readinessProbe:
          httpGet:
            path: /
            port: 8080
          periodSeconds: 2
---
apiVersion: v1
kind: Service
metadata:
  name: api
  namespace: payments
spec:
  type: ClusterIP
  selector:
    app: api
  ports:
  - name: http
    port: 80
    targetPort: http
EOF_MANIFEST

timeout 120s bash -euo pipefail <<'WAIT'
until [[ $(kubectl -n payments get pods -l app=api \
    -o 'jsonpath={range .items[*]}{.status.phase}/{.status.conditions[?(@.type=="Ready")].status}{" "}{end}') \
  == "Running/False Running/False " ]] &&
  [[ $(kubectl -n payments get endpointslices -l kubernetes.io/service-name=api \
    -o 'jsonpath={.items[*].endpoints[*].conditions.ready}') == "false false" ]]; do
  sleep 1
done
WAIT
