# Restore the payments API

The payments API stopped serving traffic after a rollout. Both API Pods are running, but neither becomes Ready, and the Service has no ready backends.

In namespace `payments`, restore the `api` Deployment to 2 desired and 2 Ready replicas. Keep a readiness probe configured on the `api` container and restore ready endpoints for the `api` Service.
