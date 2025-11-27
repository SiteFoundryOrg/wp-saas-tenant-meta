apiVersion: batch/v1
kind: CronJob
metadata:
  name: ${name}
  namespace: ${namespace}
spec:
  schedule: "${schedule}"
  jobTemplate:
    spec:
      template:
        spec:
          serviceAccountName: ${service_account_name}
          restartPolicy: OnFailure
          containers:
          - name: ${container_name}
            image: ${image}
            securityContext:
              runAsUser: 0
              runAsGroup: 0
              allowPrivilegeEscalation: true
%{ if length(env) > 0 ~}
            env:
%{ for key, value in env ~}
            - name: ${key}
              value: "${value}"
%{ endfor ~}
%{ endif ~}
            command: ["/bin/bash", "-c"]
            args:
            - |
%{ for line in split("\n", shell_script) ~}
              ${line}
%{ endfor ~}