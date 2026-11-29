#!/usr/bin/env bash
set -euo pipefail

kubectl create namespace shop --dry-run=client -o yaml |
  kubectl label --local -f - "$SCENARIO_LABEL=$SCENARIO_ID" -o yaml |
  kubectl apply -f -

kubectl apply -f - <<EOF_MANIFEST
apiVersion: apps/v1
kind: Deployment
metadata:
  name: storefront
  namespace: shop
spec:
  replicas: 2
  selector:
    matchLabels:
      app: store-front
  template:
    metadata:
      labels:
        app: store-front
    spec:
      containers:
      - name: storefront
        image: nginx:1.27
        ports:
        - name: http
          containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: storefront
  namespace: shop
spec:
  type: ClusterIP
  selector:
    app: storefront
  ports:
  - name: http
    port: 80
    targetPort: 80
EOF_MANIFEST

timeout 120s bash -euo pipefail <<'WAIT'
kubectl -n shop rollout status deployment/storefront --timeout=120s
until [[ $(kubectl -n shop get endpointslices -l kubernetes.io/service-name=storefront \
  -o 'jsonpath={.items[*].metadata.name}{"|"}{.items[*].endpoints[*].addresses[*]}') == ?*"|" ]]; do
  sleep 1
done
WAIT
