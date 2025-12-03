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
%{ if efs_pvc_name != "" ~}
            volumeMounts:
            - name: efs-storage
              mountPath: ${efs_mount_path}
%{ endif ~}
            args:
            - |
%{ for line in split("\n", shell_script) ~}
              ${line}
%{ endfor ~}
%{ if efs_pvc_name != "" ~}
          volumes:
          - name: efs-storage
            persistentVolumeClaim:
              claimName: ${efs_pvc_name}
%{ endif ~}