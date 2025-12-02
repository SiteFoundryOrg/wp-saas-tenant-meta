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

extraEnvVars: 
  - name: AWS_ACCESS_KEY_ID
    value: ${s3_access_key_id}
  - name: AWS_SECRET_ACCESS_KEY
    value: ${s3_secret_access_key}
  - name: AWS_REGION
    value: ${s3_default_region}
  - name: AS3CF_BUCKET
    value: ${s3_bucket}
  - name: AS3CF_REGION
    value: ${s3_default_region}
  - name: WP_REDIS_HOST
    value: ${cache_host}
  - name: WP_REDIS_PORT
    value: "${cache_port}"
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

# 1. 啟動檢查：確保 Nginx/PHP 起來了，且避免啟動過慢被誤殺
# 這裡可以用 TCP Socket 檢查連接埠，最快最省資源，因為只是要確認 App 活著
startupProbe:
  enabled: true
  httpGet:
    path: /wp-login.php # 改查 PHP 頁面
    port: http
    scheme: HTTP
    httpHeaders: []
  initialDelaySeconds: 0
  periodSeconds: 1      # 每秒檢查
  failureThreshold: 60  # 給它最多 60 秒的時間啟動 (避免 EFS 卡住或 PHP 初始化慢)
  successThreshold: 1

# 2. 就緒檢查：確保 "能正確服務用戶" (PHP + DB 正常)
# 必須檢查 PHP 頁面，不能查 html
readinessProbe:
  enabled: true
  httpGet:
    path: /wp-login.php # 改查 PHP 頁面
    port: http
    scheme: HTTP
    httpHeaders: []
  initialDelaySeconds: 1 # Startup 成功後 1 秒就開始查
  periodSeconds: 3       # 每 3 秒查一次 (比 1 秒溫和，不影響擴展體驗)
  timeoutSeconds: 3      # PHP 處理需要一點時間，給它 3 秒
  failureThreshold: 3    # 連續失敗 3 次 (約 9-12秒) 才切斷流量
  successThreshold: 1

# 3. 存活檢查：長時間運行監控
# 如果死當，負責重啟 Pod
livenessProbe:
  enabled: true
  httpGet:
    path: /wp-login.php # 同樣檢查 PHP
    port: http
    scheme: HTTP
  initialDelaySeconds: 5 # Startup 成功後 5 秒開始
  periodSeconds: 10      # 每 10 秒查一次即可 (不用太頻繁，節省資源)
  timeoutSeconds: 5
  failureThreshold: 3    # 連續失敗 3 次才重啟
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




