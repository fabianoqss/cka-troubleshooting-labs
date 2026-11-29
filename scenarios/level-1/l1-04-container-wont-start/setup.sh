#!/usr/bin/env bash
set -euo pipefail

kubectl create namespace messaging --dry-run=client -o yaml | kubectl label --local -f - "$SCENARIO_LABEL=$SCENARIO_ID" -o yaml | kubectl apply -f -

kubectl apply -f - <<EOF
apiVersion: v1
kind: ConfigMap
metadata:
  name: notifier-config
  namespace: messaging
data:
  SMTP_SERVER: smtp.example.internal
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: notifier
  namespace: messaging
spec:
  replicas: 1
  selector:
    matchLabels:
      app: notifier
  template:
    metadata:
      labels:
        app: notifier
    spec:
      containers:
        - name: notifier
          image: busybox:1.36
          command: ["sh", "-c", "sleep 3600"]
          env:
            - name: SMTP_HOST
              valueFrom:
                configMapKeyRef:
                  name: notifier-config
                  key: SMTP_HOST
EOF

for _ in $(seq 1 60); do
  if kubectl get pods -n messaging -l app=notifier -o jsonpath='{.items[0].status.containerStatuses[0].state.waiting.reason}' 2>/dev/null | grep -qx 'CreateContainerConfigError'; then
    exit 0
  fi
  sleep 2
done

echo "Timed out waiting for CreateContainerConfigError" >&2
exit 1
