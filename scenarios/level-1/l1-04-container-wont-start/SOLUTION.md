# Solution: Container Fails to Start

## Diagnosis

1. Check the pods in namespace `messaging`:

   ```bash
   kubectl get pods -n messaging
   ```

   The `notifier` pod shows status `CreateContainerConfigError`.

2. Describe the pod to see why container configuration failed:

   ```bash
   kubectl describe pod -n messaging -l app=notifier
   ```

   In the Events section, kubelet reports an error such as:
   `Error: couldn't find key SMTP_HOST in ConfigMap messaging/notifier-config`.

3. Inspect the ConfigMap to see what keys are actually present:

   ```bash
   kubectl get configmap notifier-config -n messaging -o yaml
   ```

   The ConfigMap defines `SMTP_SERVER: smtp.example.internal` instead of `SMTP_HOST`.

## Fix

The env var asks for key `SMTP_HOST`, but the ConfigMap stores the value under `SMTP_SERVER`. Two fixes are valid; pick the one that changes the fewest things your team depends on.

### Option A: point the Deployment at the existing key

```bash
kubectl patch deployment notifier -n messaging --type=json \
  -p '[{"op":"replace","path":"/spec/template/spec/containers/0/env/0/valueFrom/configMapKeyRef/key","value":"SMTP_SERVER"}]'
kubectl rollout status deployment/notifier -n messaging --timeout=120s
```

Or `kubectl edit deployment notifier -n messaging` and change the reference:

```yaml
env:
  - name: SMTP_HOST
    valueFrom:
      configMapKeyRef:
        name: notifier-config
        key: SMTP_SERVER
```

Changing the pod template triggers a new rollout.

### Option B: add the expected key to the ConfigMap

```bash
kubectl patch configmap notifier-config -n messaging --type=merge -p '{"data":{"SMTP_HOST":"smtp.example.internal"}}'
kubectl rollout status deployment/notifier -n messaging --timeout=120s
```

No rollout is needed: the kubelet keeps retrying the failed container and picks up the new key on a later attempt.

## Why it happened

The `notifier` container's `SMTP_HOST` environment variable uses `valueFrom.configMapKeyRef` pointing to key `SMTP_HOST` in ConfigMap `notifier-config`. By default (`optional: false`), kubelet refuses to start a container when a referenced ConfigMap or key does not exist, leaving the pod in `CreateContainerConfigError`. Once the key is added to the ConfigMap, kubelet's periodic retry picks it up and starts the container.

## Exam tip

Whenever you see `CreateContainerConfigError`, run `kubectl describe pod` immediately—the Events section almost always names the exact missing Secret, ConfigMap, or key.
