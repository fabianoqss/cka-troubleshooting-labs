# Restore storefront access

## Diagnosis

1. Run `kubectl -n shop get deployment storefront` to confirm that both replicas are Ready.
2. Run `kubectl -n shop get endpointslices -l kubernetes.io/service-name=storefront` to confirm that the Service has no backend addresses.
3. Run `kubectl -n shop get service storefront -o yaml` to inspect its selector and port. The Service listens on port 80 and selects `app: storefront`.
4. Run `kubectl -n shop get pods --show-labels` and compare the values. Both storefront Pods have `app: store-front`.

## Fix

Update the Service selector in place.

```bash
kubectl -n shop patch service storefront --type=merge -p '{"spec":{"selector":{"app":"store-front"}}}'
```

To make the same change in YAML, run `kubectl -n shop edit service storefront` and set the selector as shown below.

```yaml
spec:
  selector:
    app: store-front
```

Run `kubectl -n shop get endpointslices -l kubernetes.io/service-name=storefront -o yaml` to confirm that the controller has populated the backend addresses and marked the endpoints ready.

## Why it happened

A Service selector matches Pod labels by exact key and value within the Service's namespace. The values `storefront` and `store-front` differ, so the EndpointSlice controller found no matching Pods.

## Exam tip

When the Deployment is healthy, compare the Service selector with the live Pod labels before investigating application logs.
