# Restore the reporting workload

The analytics team deployed a workload for its reporting dashboard. All three Pods remain Pending, and the dashboard is unavailable.

In namespace `analytics`, restore the `reporting` Deployment to 3 desired and 3 Ready replicas. Keep a memory request between 32Mi and 1Gi, inclusive, on the `reporting` container.
