# Restore the payments API

## Diagnosis

1. Run `kubectl -n payments get deployment api` and `kubectl -n payments get pods -l app=api`. The Pods are Running, but their containers are unready.
2. Run `kubectl -n payments describe pods -l app=api`. The events show readiness probe failures with a connection refused on port `8080`.
3. Run `kubectl -n payments get deployment api -o yaml`. The HTTP readiness probe targets `8080`, while the container uses the stock nginx configuration and declares port `80`.
4. Run `kubectl -n payments get endpointslices -l kubernetes.io/service-name=api -o yaml`. The Pod addresses are present with `conditions.ready: false`.

## Fix

Set the readiness probe's HTTP port to `80`.

```bash
kubectl -n payments patch deployment api --type=strategic \
  -p '{"spec":{"template":{"spec":{"containers":[{"name":"api","readinessProbe":{"httpGet":{"port":80}}}]}}}}'
kubectl -n payments rollout status deployment/api --timeout=120s
```

To make the same change in YAML, run `kubectl -n payments edit deployment api` and update the probe in the existing `api` container entry.

```yaml
spec:
  template:
    spec:
      containers:
      - name: api
        readinessProbe:
          httpGet:
            path: /
            port: 80
          periodSeconds: 2
```

Run `kubectl -n payments get endpointslices -l kubernetes.io/service-name=api -o yaml` to confirm that the new endpoints are ready.

## Why it happened

The kubelet sends the readiness probe directly to the Pod IP on the configured port. nginx listens on port `80`, so the probe to port `8080` fails. The container keeps running, but the unready Pods are ineligible for normal Service traffic.

## Exam tip

A Pod's `Running` phase and its `Ready` condition tell you different things. If a running Pod is unready, check the probe events and compare the probe configuration with the application's listening port.
