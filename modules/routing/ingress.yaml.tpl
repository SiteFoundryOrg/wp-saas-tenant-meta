apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: ${name}
  namespace: ${namespace}
  annotations:
    traefik.ingress.kubernetes.io/router.middlewares: ${namespace}-tenant-header@kubernetescrd
spec:
  rules:
%{ for host in hosts ~}
    - host: ${host}
      http:
        paths:
          - path: ${path}
            pathType: Prefix
            backend:
              service:
                name: ${service_name}
                port:
                  number: ${service_port}
%{ endfor ~}
