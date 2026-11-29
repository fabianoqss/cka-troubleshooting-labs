# Restore storefront access

The online shop's storefront is unavailable through its internal Service, although the application replicas are Ready.

In namespace `shop`, restore the `storefront` Service on TCP port 80. The Service must have ready endpoints backed by Pods of the `storefront` Deployment, and the Deployment must have 2 desired and 2 Ready replicas.
