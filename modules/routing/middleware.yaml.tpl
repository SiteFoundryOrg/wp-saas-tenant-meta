apiVersion: traefik.io/v1alpha1
kind: Middleware
metadata:
  name: tenant-header
  namespace: ${namespace}
spec:
  headers:
    customRequestHeaders:
      X-APP-ID: ${tenant_id}

