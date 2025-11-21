# Copyright Broadcom, Inc. All Rights Reserved.
# SPDX-License-Identifier: APACHE-2.0

## WordPress Helm Chart - Templated for Multi-Tenant SaaS
## Template Variables are marked with dollar-sign-brace syntax
## Control plane should render this template with tenant-specific values

## @section Global parameters
global:
  imageRegistry: ""
  imagePullSecrets: []
  defaultStorageClass: ""
  security:
    allowInsecureImages: false
  compatibility:
    openshift:
      adaptSecurityContext: auto
  defaultFips: restricted

## @section Common parameters
kubeVersion: ""
nameOverride: ""
fullnameOverride: "wordpress"
commonLabels:
  tenant-id: "${tenant_id}"
  environment: "${environment}"
commonAnnotations: {}
clusterDomain: cluster.local
extraDeploy: []
usePasswordFiles: true
diagnosticMode:
  enabled: false
  command:
    - sleep
  args:
    - infinity

## @section WordPress Image parameters
image:
  registry: registry-1.docker.io
  repository: bitnami/wordpress
  tag: ${wordpress_version}
  digest: ""
  pullPolicy: IfNotPresent
  pullSecrets: []
  debug: false

## @section WordPress Configuration parameters
wordpressUsername: ${wordpress_admin_username}
wordpressPassword: ${wordpress_admin_password}
existingSecret: ""
wordpressEmail: ${wordpress_admin_email}
wordpressFirstName: ${wordpress_admin_first_name}
wordpressLastName: ${wordpress_admin_last_name}
wordpressBlogName: ${wordpress_blog_name}
wordpressTablePrefix: wp_
wordpressScheme: ${wordpress_scheme}
wordpressSkipInstall: false
wordpressExtraConfigContent: ""
wordpressConfiguration: ""
existingWordPressConfigurationSecret: ""
wordpressConfigureCache: ${enable_cache}
wordpressPlugins: none
apacheConfiguration: ""
existingApacheConfigurationConfigMap: ""
customPostInitScripts: {}

## SMTP Configuration
smtpHost: "${smtp_host}"
smtpPort: "${smtp_port}"
smtpUser: "${smtp_user}"
smtpPassword: "${smtp_password}"
smtpProtocol: "${smtp_protocol}"
smtpFromEmail: "${smtp_from_email}"
smtpFromName: "${smtp_from_name}"
smtpExistingSecret: ""

allowEmptyPassword: false
allowOverrideNone: false
overrideDatabaseSettings: false
htaccessPersistenceEnabled: false
# Force WordPress to create wp-config.php even if volume appears to have data
# wordpressSkipInstall: false
customHTAccessCM: ""
command: []
args: []
extraEnvVars: []
extraEnvVarsCM: ""
extraEnvVarsSecret: ""

## @section WordPress Multisite Configuration
multisite:
  enable: ${multisite_enabled}
  host: "${multisite_host}"
  networkType: ${multisite_network_type}
  enableNipIoRedirect: false

## @section WordPress deployment parameters
replicaCount: ${replica_count}
updateStrategy:
  type: RollingUpdate
schedulerName: ""
terminationGracePeriodSeconds: ""
topologySpreadConstraints: []
priorityClassName: ""
automountServiceAccountToken: false
hostAliases:
  - ip: "127.0.0.1"
    hostnames:
      - "status.localhost"



# extraVolumes: 
#   - name: uploads
#     emptyDir: {}
# extraVolumeMounts:
#   - name: uploads
#     mountPath: /bitnami/wordpress/wp-content/uploads
#     readOnly: true # force user to upload via S3 bucket instead of local filesystem
sidecars:
  - name: wordpress-sidecar
    image: bitnami/wordpress:${wordpress_version}
    imagePullPolicy: IfNotPresent
    securityContext:
      runAsUser: ${run_as_user}
      runAsGroup: ${run_as_group}
      allowPrivilegeEscalation: true
    env:
      - name: PLUGIN_NAMES
        value: ${plugin_names}
    command: ["/bin/sh", "-c"]
    args:
      - |
        while true; do
          # make sure wp is ok
          curl http://localhost:8080/readme.html > /dev/null 2>&1
          if [ $? -ne 0 ]; then
              sleep 10
              continue
          fi
          echo "WordPress is running"
          echo "Installing plugins..."
          wp plugin install $PLUGIN_NAMES --activate --allow-root || true
          # make sure uploads are read only
          echo "Making uploads read only..."
          chmod 444 /bitnami/wordpress/wp-content/uploads || true
          echo "Uploads are now read only"
          # sleep for 24 hours
          sleep 86400
        done
    resources:
      limits:
        cpu: 100m
        memory: 128Mi
      requests:
        cpu: 50m
        memory: 64Mi
    volumeMounts:
      - name: wordpress-data
        mountPath: /bitnami
      
initContainers: []
podLabels:
  tenant-id: "${tenant_id}"
podAnnotations: {}
podAffinityPreset: ""
podAntiAffinityPreset: soft
nodeAffinityPreset:
  type: ""
  key: ""
  values: []
affinity: {}
nodeSelector: {}
tolerations: []

## Resource Configuration - Calculated by Control Plane based on Tier
resourcesPreset: "none"
resources:
  requests:
    cpu: ${cpu_request}
    memory: ${memory_request}
  limits:
    cpu: ${cpu_limit}
    memory: ${memory_limit}

fips:
  openssl: ""

## Container ports
containerPorts:
  http: 8080
  https: 8443
extraContainerPorts: []

## Security Context
podSecurityContext:
  enabled: true  # Enable to ensure fsGroup is applied (directory already has correct ownership from init job)
  fsGroupChangePolicy: Always
  sysctls: []
  supplementalGroups: []
  fsGroup: 0

containerSecurityContext:
  enabled: true
  seLinuxOptions: {}
  runAsUser: ${run_as_user}
  runAsGroup: ${run_as_group}
  runAsNonRoot: true
  privileged: false
  readOnlyRootFilesystem: false
  allowPrivilegeEscalation: false
  capabilities:
    drop: ["ALL"]
  seccompProfile:
    type: "RuntimeDefault"

## Probes
livenessProbe:
  enabled: true
  httpGet:
    path: /readme.html
    port: http
    scheme: HTTP
  initialDelaySeconds: 120
  periodSeconds: 10
  timeoutSeconds: 5
  failureThreshold: 6
  successThreshold: 1

readinessProbe:
  enabled: true
  httpGet:
    path: /readme.html
    port: http
    scheme: HTTP
    httpHeaders: []
  initialDelaySeconds: 30
  periodSeconds: 10
  timeoutSeconds: 5
  failureThreshold: 6
  successThreshold: 1

startupProbe:
  enabled: false
  httpGet:
    path: /wp-login.php
    port: http
    scheme: HTTP
    httpHeaders: []
  initialDelaySeconds: 30
  periodSeconds: 10
  timeoutSeconds: 5
  failureThreshold: 6
  successThreshold: 1

customLivenessProbe: {}
customReadinessProbe: {}
customStartupProbe: {}
lifecycleHooks: {}

## @section Traffic Exposure Parameters
service:
  type: ClusterIP
  ports:
    http: 80
    https: 443
  httpsTargetPort: https
  nodePorts:
    http: ""
    https: ""
  sessionAffinity: None
  sessionAffinityConfig: {}
  clusterIP: ""
  loadBalancerIP: ""
  loadBalancerSourceRanges: []
  externalTrafficPolicy: Cluster
  annotations: {}
  extraPorts: []

## Ingress Configuration
ingress:
  enabled: false

secondaryIngress:
  enabled: false

## @section Persistence Parameters
## Use chart's default persistence for WordPress data (wp-content, plugins, themes, uploads)
## Additional volumes are mounted for PHP and Apache configs via extraVolumes
persistence:
  enabled: true
  storageClass: "${storage_class}"
  accessModes:
    - ReadWriteMany
  size: ${storage_size}
  dataSource: {}
  existingClaim: "${existing_pvc_name}"
  selector: {}
 
## @section Other Parameters
serviceAccount:
  create: true
  name: ""
  automountServiceAccountToken: false
  annotations: {}

pdb:
  create: ${pdb_enabled}
  minAvailable: ""
  maxUnavailable: ""

## Autoscaling - Controlled by tier
autoscaling:
  enabled: ${autoscaling_enabled}
  minReplicas: ${autoscaling_min_replicas}
  maxReplicas: ${autoscaling_max_replicas}
  targetCPU: ${autoscaling_target_cpu}
  targetMemory: ${autoscaling_target_memory}

## @section Metrics Parameters
metrics:
  enabled: ${metrics_enabled}
  image:
    registry: registry-1.docker.io
    repository: bitnami/apache-exporter
    tag: latest
    digest: ""
    pullPolicy: IfNotPresent
    pullSecrets: []
  containerPorts:
    metrics: 9117
  livenessProbe:
    enabled: true
    initialDelaySeconds: 15
    periodSeconds: 10
    timeoutSeconds: 5
    failureThreshold: 3
    successThreshold: 1
  readinessProbe:
    enabled: true
    initialDelaySeconds: 5
    periodSeconds: 10
    timeoutSeconds: 3
    failureThreshold: 3
    successThreshold: 1
  startupProbe:
    enabled: false
    initialDelaySeconds: 10
    periodSeconds: 10
    timeoutSeconds: 1
    failureThreshold: 15
    successThreshold: 1
  customLivenessProbe: {}
  customReadinessProbe: {}
  customStartupProbe: {}
  resourcesPreset: "nano"
  resources: {}
  fips:
    openssl: ""
  containerSecurityContext:
    enabled: true
    seLinuxOptions: {}
    runAsUser: ${run_as_user}
    runAsGroup: ${run_as_group}
    runAsNonRoot: true
    privileged: false
    readOnlyRootFilesystem: false
    allowPrivilegeEscalation: false
    capabilities:
      drop: ["ALL"]
    seccompProfile:
      type: "RuntimeDefault"
  service:
    ports:
      metrics: 9150
    annotations:
      prometheus.io/scrape: "true"
      prometheus.io/port: "{{ .Values.metrics.containerPorts.metrics }}"
  serviceMonitor:
    enabled: ${service_monitor_enabled}
    namespace: ""
    interval: ""
    scrapeTimeout: ""
    labels: {}
    selector: {}
    relabelings: []
    metricRelabelings: []
    honorLabels: false
    jobLabel: ""

## @section NetworkPolicy parameters
networkPolicy:
  enabled: ${network_policy_enabled}
  allowExternal: true
  allowExternalEgress: true
  extraIngress: []
  extraEgress: []
  ingressNSMatchLabels: {}
  ingressNSPodMatchLabels: {}

## @section Database Parameters
mariadb:
  enabled: false

## External Database Configuration
externalDatabase:
  host: ${db_host}
  port: ${db_port}
  user: ${db_username}
  password: ${db_password}
  database: ${db_name}
  existingSecret: ""

## Memcached Configuration
memcached:
  enabled: ${memcached_enabled}
  auth:
    enabled: false
    username: ""
    password: ""
    existingPasswordSecret: ""
  service:
    port: 11211
  resourcesPreset: "nano"
  resources: {}
  fips:
    openssl: ""

externalCache:
  host: ${cache_host}
  port: ${cache_port}

