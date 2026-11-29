#!/usr/bin/env bash
set -euo pipefail

kubectl patch configmap notifier-config -n messaging --type=merge -p '{"data":{"SMTP_HOST":"smtp.example.internal"}}'
kubectl rollout status deployment/notifier -n messaging --timeout=120s
