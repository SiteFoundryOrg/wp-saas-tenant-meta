# Kubernetes Proxy Job Module

This module creates a Kubernetes CronJob that executes scripts inside target pods using `kubectl exec`. This is useful when you need to run scripts in the context of an existing pod (like WordPress) rather than in a separate job container.

## How It Works

1. The proxy job runs in a container with `kubectl` access
2. It waits for the target pod to be ready
3. It copies the script content into the target pod
4. It executes the script inside the target pod using `kubectl exec`
5. It cleans up the temporary script file

## Usage

```hcl
module "my_proxy_job" {
  source               = "../k8s/proxy-job"
  name                 = "my-job-name"
  namespace            = "job-namespace"
  target_namespace     = "target-pod-namespace"
  service_account_name = "service-account-with-kubectl-access"
  schedule             = "0 2 * * 0"  # Weekly on Sunday at 2 AM
  container_name       = "my-container"
  image                = "image-with-kubectl"
  shell_script_path    = "${path.module}/my-script.sh"
  script_name          = "my-script.sh"  # Name of the script file
  
  env = {
    MY_ENV_VAR = "value"
  }
}
```

## Requirements

- The job container image must have `kubectl` installed
- The service account must have permissions to:
  - List and get pods in the target namespace
  - Execute commands in pods (`pods/exec` resource)
- The target pod must have a label `app=wordpress` (or modify the template for different selectors)

## Variables

- `name`: Name of the proxy job
- `namespace`: Namespace where the proxy job runs
- `target_namespace`: Namespace where the target pod is located
- `service_account_name`: Service account with kubectl permissions
- `schedule`: Cron schedule for the job
- `container_name`: Name of the proxy job container
- `image`: Container image (must have kubectl)
- `shell_script_path`: Path to the script file to execute
- `script_name`: Name of the script file (defaults to "script.sh")
- `env`: Environment variables for the proxy container
