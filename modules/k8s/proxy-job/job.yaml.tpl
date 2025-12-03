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
              # Wait for WordPress pod to be ready
              echo "Waiting for WordPress pod to be ready..."
              
              # First check if any WordPress pods exist
              echo "Checking for WordPress pods in namespace ${target_namespace}..."
              kubectl get pods -n ${target_namespace} -l app.kubernetes.io/name=wordpress
              
              # Wait for WordPress pod to be ready (using correct label)
              kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=wordpress -n ${target_namespace} --timeout=300s
              
              # Get the WordPress pod name (using correct label)
              WP_POD=$(kubectl get pods -n ${target_namespace} -l app.kubernetes.io/name=wordpress -o jsonpath='{.items[0].metadata.name}')
              
              if [ -z "$WP_POD" ]; then
                echo "Error: No WordPress pod found with label app.kubernetes.io/name=wordpress"
                echo "Available pods in namespace ${target_namespace}:"
                kubectl get pods -n ${target_namespace}
                exit 1
              fi
              
              echo "Found WordPress pod: $WP_POD"
              
              # Copy the script to the WordPress pod
              echo "Copying script to WordPress pod..."
              kubectl exec -n ${target_namespace} $WP_POD  -- mkdir -p /tmp/scripts
              
              # Create the script content in the pod, timestamp as the name
              SCRIPT_NAME="script_$(date +%s)_$$.sh"
              echo "Creating script: $SCRIPT_NAME"
              
              # Create script by decoding base64 encoded content
              echo "Creating and uploading script to WordPress pod..."
              if ! echo '${shell_script}' | base64 -d | kubectl exec -i -n ${target_namespace} $WP_POD  -- tee /tmp/scripts/$SCRIPT_NAME > /dev/null; then
                echo "Error: Failed to upload script to WordPress pod"
                exit 1
              fi
              
              # Make the script executable and run it
              echo "Making script executable..."
              if ! kubectl exec -n ${target_namespace} $WP_POD  -- chmod +x /tmp/scripts/$SCRIPT_NAME; then
                echo "Error: Failed to make script executable"
                exit 1
              fi
              
              echo "Executing script in WordPress pod as root..."
              if ! kubectl exec -n ${target_namespace} $WP_POD  -- /bin/bash /tmp/scripts/$SCRIPT_NAME; then
                echo "Error: Script execution failed"
                # Still try to clean up even if script failed
                # kubectl exec -n ${target_namespace} $WP_POD  -- rm -f /tmp/scripts/$SCRIPT_NAME || true
                exit 1
              fi
              
              # Clean up
              # kubectl exec -n ${target_namespace} $WP_POD  -- rm -f /tmp/scripts/$SCRIPT_NAME
              
              echo "Script execution completed"
%{ if efs_pvc_name != "" ~}
          volumes:
          - name: efs-storage
            persistentVolumeClaim:
              claimName: ${efs_pvc_name}
%{ endif ~}