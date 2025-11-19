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
extraVolumes:
  # PHP configuration directory (for php.ini) - mounted separately to allow writing
  - name: php-persistent-config
    persistentVolumeClaim:
      claimName: "${existing_pvc_name}"
  # Apache configuration directory - mounted separately to allow writing
  - name: apache-persistent-config
    persistentVolumeClaim:
      claimName: "${existing_pvc_name}"
  # tmp volume is used for php.ini and Apache config files
  # - name: php-empty-dir
  #   emptyDir: {}
  # - name: apache-empty-dir
  #   emptyDir: {}
  - name: tmp-empty-dir
    emptyDir: {}
  - name: var-run-empty-dir
    emptyDir: {}
extraVolumeMounts:
  # PHP configuration - allows writing to php.ini
  - name: php-persistent-config #php-empty-dir
    mountPath: /opt/bitnami/php/etc
    subPath: php/etc
  # Apache configuration - allows writing to Apache config files
  # - name: apache-persistent-config #apache-empty-dir
  #   mountPath: /opt/bitnami/apache/conf
  #   subPath: apache/conf
  - name: tmp-empty-dir
    mountPath: /tmp
  - name: var-run-empty-dir
    mountPath: /var/run
sidecars: []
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
  fsGroup: 1000

containerSecurityContext:
  enabled: true
  seLinuxOptions: {}
  runAsUser: 1000
  runAsGroup: 1000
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
    path: /wp-login.php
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
    path: /wp-login.php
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
  type: ${service_type}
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
  pathType: ImplementationSpecific
  apiVersion: ""
  ingressClassName: "${ingress_class_name}"
  hostname: ${primary_domain}
  path: /
  annotations:
    cert-manager.io/cluster-issuer: "${cert_manager_issuer}"
  tls: ${ingress_tls_enabled}
  tlsWwwPrefix: false
  selfSigned: false
  extraHosts: []
  extraPaths: []
  extraTls: []
  secrets: []
  extraRules: []

secondaryIngress:
  enabled: false
  pathType: ImplementationSpecific
  apiVersion: ""
  ingressClassName: ""
  hostname: wordpress.local
  path: /
  annotations: {}
  tls: false
  tlsWwwPrefix: false
  selfSigned: false
  extraHosts: []
  extraPaths: []
  extraTls: []
  secrets: []
  extraRules: []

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
  annotations:
    efs-access-point-id: "${efs_access_point_id}"
 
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
    runAsUser: 1000
    runAsGroup: 1000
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

