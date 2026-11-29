# Restore the reporting workload

## Diagnosis

1. Run `kubectl -n analytics get deployment reporting` and `kubectl -n analytics get pods -o wide`. The Deployment has no Ready replicas, and its Pods are Pending with no assigned node.
2. Run `kubectl -n analytics describe pods -l app=reporting`. The `FailedScheduling` events report `Insufficient memory` on eligible nodes, and the container requests `200Gi` of memory.
3. Run `kubectl -n analytics get deployment reporting -o yaml` and check `spec.template.spec.containers`. The memory request comes from the Deployment's Pod template.

## Fix

Set the reporting container's memory request to `128Mi`.

```bash
kubectl -n analytics set resources deployment/reporting -c reporting --requests=memory=128Mi
kubectl -n analytics rollout status deployment/reporting --timeout=120s
```

To make the same change in YAML, run `kubectl -n analytics edit deployment reporting` and update the memory request in the existing `reporting` container entry.

```yaml
spec:
  template:
    spec:
      containers:
      - name: reporting
        resources:
          requests:
            memory: 128Mi
```

## Why it happened

The scheduler checks whether a Pod's resource requests fit within a node's allocatable resources after accounting for requests already assigned to that node. A single Pod needs a node that can fit its request. Here, the `200Gi` request prevented all three Pods from being scheduled.

## Exam tip

Start with the Pod's scheduling events. For a resource-fit failure, review the owning workload's requests and the nodes' allocatable resources.
