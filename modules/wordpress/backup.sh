#!/bin/bash

# WordPress Backup Script
# This script creates a backup of WordPress by:
# 1. Exporting MySQL database using wp db export
# 2. Copying /bitnami folder
# 3. Compressing both together
# 4. Uploading to S3
# Designed for use in Kubernetes Jobs - reads configuration from environment variables

set -euo pipefail

# Color definitions (optimized for dark backgrounds)
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[1;36m'  # Bright cyan for dark backgrounds
NC='\033[0m' # No Color

# Read configuration from environment variables
NAMESPACE="${NAMESPACE:-}"
AWS_ACCESS_KEY_ID="${AWS_ACCESS_KEY_ID:-}"
AWS_SECRET_ACCESS_KEY="${AWS_SECRET_ACCESS_KEY:-}"
AWS_BUCKET="${AWS_BUCKET:-}"
AWS_DEFAULT_REGION="${AWS_DEFAULT_REGION:-}"
TENANT_ID="${TENANT_ID:-}"
DB_NAME="${DB_NAME:-}"


if [[ -z "$TENANT_ID" ]]; then
    echo -e "${RED}Error: TENANT_ID environment variable must be set${NC}"
    exit 1
fi

# Check if namespace is provided
if [[ -z "$NAMESPACE" ]]; then
    echo -e "${RED}Error: NAMESPACE environment variable must be set${NC}"
    exit 1
fi

# Check if AWS credentials are provided
if [[ -z "$AWS_ACCESS_KEY_ID" ]]; then
    echo -e "${RED}Error: AWS_ACCESS_KEY_ID environment variable must be set${NC}"
    exit 1
fi

if [[ -z "$AWS_SECRET_ACCESS_KEY" ]]; then
    echo -e "${RED}Error: AWS_SECRET_ACCESS_KEY environment variable must be set${NC}"
    exit 1
fi

if [[ -z "$AWS_BUCKET" ]]; then
    echo -e "${RED}Error: AWS_BUCKET environment variable must be set${NC}"
    exit 1
fi

if [[ -z "$AWS_DEFAULT_REGION" ]]; then
    echo -e "${RED}Error: AWS_DEFAULT_REGION environment variable must be set${NC}"
    exit 1
fi

# Check if kubectl is available
if ! command -v kubectl &> /dev/null; then
    echo -e "${RED}Error: kubectl is not installed or not in PATH${NC}"
    exit 1
fi

# Setup log file early (before any kubectl commands)
LOG_DIR="/tmp/wordpress-backup-logs"
mkdir -p "$LOG_DIR"
TIMESTAMP=$(date +%Y%m%d-%H%M%S)
TENANT_PREFIX="${TENANT_ID:-backup}"
LOG_FILE="${LOG_DIR}/backup-${TENANT_PREFIX}-${TIMESTAMP}.log"

# Function to log messages
log_message() {
    local message="$1"
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $message" | tee -a "$LOG_FILE"
}

log_message "Starting backup process for tenant: $TENANT_PREFIX"
log_message "Log file: $LOG_FILE"

# Check if namespace exists
if ! kubectl get namespace "$NAMESPACE" &>> "$LOG_FILE"; then
    echo -e "${RED}Error: Namespace '$NAMESPACE' does not exist${NC}"
    log_message "ERROR: Namespace '$NAMESPACE' does not exist"
    exit 1
fi

# Automatically find WordPress pod
echo -e "${CYAN}Searching for WordPress pods in namespace '$NAMESPACE'...${NC}"

# Get WordPress pods (usually start with wordpress-)
PODS=$(kubectl get pods -n "$NAMESPACE" -l app.kubernetes.io/name=wordpress -o jsonpath='{.items[*].metadata.name}' 2>>"$LOG_FILE" || echo "")

# If not found, try other common label selectors
if [[ -z "$PODS" ]]; then
    PODS=$(kubectl get pods -n "$NAMESPACE" -o jsonpath='{.items[?(@.metadata.name=~"wordpress.*")].metadata.name}' 2>>"$LOG_FILE" || echo "")
fi

# If still not found, list all pods
if [[ -z "$PODS" ]]; then
    echo -e "${YELLOW}Warning: No WordPress-labeled pods found, listing all pods:${NC}"
    ALL_PODS=$(kubectl get pods -n "$NAMESPACE" -o jsonpath='{.items[*].metadata.name}' 2>>"$LOG_FILE")
    if [[ -z "$ALL_PODS" ]]; then
        echo -e "${RED}Error: No pods found in namespace '$NAMESPACE'${NC}"
        exit 1
    fi
    PODS="$ALL_PODS"
fi

# Convert pods to array
IFS=' ' read -ra POD_ARRAY <<< "$PODS"

# Check if there are any pods
if [[ ${#POD_ARRAY[@]} -eq 0 ]]; then
    echo -e "${RED}Error: No pods found${NC}"
    exit 1
fi

# Automatically select the first pod
POD_NAME="${POD_ARRAY[0]}"
if [[ ${#POD_ARRAY[@]} -gt 1 ]]; then
    echo -e "${YELLOW}Found ${#POD_ARRAY[@]} pod(s), automatically selecting the first one: $POD_NAME${NC}"
else
    echo -e "${GREEN}Found pod: $POD_NAME${NC}"
fi

# Check if pod exists
if ! kubectl get pod "$POD_NAME" -n "$NAMESPACE" &>> "$LOG_FILE"; then
    echo -e "${RED}Error: Pod '$POD_NAME' does not exist in namespace '$NAMESPACE'${NC}"
    log_message "ERROR: Pod '$POD_NAME' does not exist in namespace '$NAMESPACE'"
    exit 1
fi

# Check pod status
POD_STATUS=$(kubectl get pod "$POD_NAME" -n "$NAMESPACE" -o jsonpath='{.status.phase}' 2>>"$LOG_FILE")
if [[ "$POD_STATUS" != "Running" ]]; then
    echo -e "${YELLOW}Warning: Pod status is '$POD_STATUS', commands may not execute properly${NC}"
fi

# Generate backup filename (TIMESTAMP already defined above, the backup file will be sent under tenant folder)
BACKUP_FILENAME="backup-${TIMESTAMP}.tar.gz"

# Paths inside the pod
POD_BACKUP_DIR="/tmp/wordpress-backup"
POD_MYSQL_DUMP="${POD_BACKUP_DIR}/mysql-dump.sql"
POD_BITNAMI_TAR="${POD_BACKUP_DIR}/bitnami-folder.tar"
POD_FINAL_BACKUP="${POD_BACKUP_DIR}/${BACKUP_FILENAME}"

echo ""
echo -e "${CYAN}Configuration Summary:${NC}"
echo -e "  Namespace: $NAMESPACE"
echo -e "  Pod: $POD_NAME"
echo -e "  S3 Bucket: $AWS_BUCKET"
echo -e "  Region: $AWS_DEFAULT_REGION"
echo -e "  Backup Filename: $BACKUP_FILENAME"
echo ""

# Step 1: Create backup directory in pod
echo -e "${CYAN}Step 1: Creating backup directory in pod...${NC}"
log_message "Step 1: Creating backup directory in pod"
if kubectl exec -n "$NAMESPACE" "$POD_NAME" -- mkdir -p "$POD_BACKUP_DIR" 2>>"$LOG_FILE"; then
    echo -e "${GREEN}✓ Backup directory created${NC}"
    log_message "SUCCESS: Backup directory created"
else
    echo -e "${RED}✗ Failed to create backup directory in pod${NC}"
    log_message "ERROR: Failed to create backup directory in pod"
    exit 1
fi

# Step 2: Export MySQL database in pod
echo -e "${CYAN}Step 2: Exporting MySQL database...${NC}"
log_message "Step 2: Exporting MySQL database"
EXEC_OUTPUT=$(kubectl exec -n "$NAMESPACE" "$POD_NAME" -- sh -c "wp db export '$POD_MYSQL_DUMP' --allow-root 2>&1")
EXEC_EXIT_CODE=$?
log_message "Database export command exit code: $EXEC_EXIT_CODE"
log_message "Database export output: $EXEC_OUTPUT"

if [[ $EXEC_EXIT_CODE -eq 0 ]]; then
    # Verify the dump file exists and is not empty
    DUMP_CHECK=$(kubectl exec -n "$NAMESPACE" "$POD_NAME" -- sh -c "test -s '$POD_MYSQL_DUMP' && echo 'exists' || echo 'missing'" 2>>"$LOG_FILE")
    log_message "Dump file check result: $DUMP_CHECK"
    if [[ "$DUMP_CHECK" == "exists" ]]; then
        DUMP_SIZE=$(kubectl exec -n "$NAMESPACE" "$POD_NAME" -- sh -c "du -h '$POD_MYSQL_DUMP' | cut -f1" 2>>"$LOG_FILE")
        echo -e "${GREEN}✓ Successfully exported database (size: $DUMP_SIZE)${NC}"
        log_message "SUCCESS: Database exported successfully (size: $DUMP_SIZE)"
    else
        echo -e "${RED}✗ Database export file is empty or missing${NC}"
        log_message "ERROR: Database export file is empty or missing"
        kubectl exec -n "$NAMESPACE" "$POD_NAME" -- rm -rf "$POD_BACKUP_DIR" 2>>"$LOG_FILE" || true
        exit 1
    fi
else
    echo -e "${RED}✗ Failed to export database${NC}"
    echo -e "${RED}Error output:${NC}"
    echo "$EXEC_OUTPUT"
    log_message "ERROR: Failed to export database"
    log_message "Error output: $EXEC_OUTPUT"
    kubectl exec -n "$NAMESPACE" "$POD_NAME" -- rm -rf "$POD_BACKUP_DIR" 2>>"$LOG_FILE" || true
    exit 1
fi

# Step 3: Create tar archive of /bitnami folder in pod
echo -e "${CYAN}Step 3: Creating archive of /bitnami folder...${NC}"
log_message "Step 3: Creating archive of /bitnami folder"
TAR_OUTPUT=$(kubectl exec -n "$NAMESPACE" "$POD_NAME" -- tar cf "$POD_BITNAMI_TAR" -C / bitnami 2>&1)
TAR_EXIT_CODE=$?
log_message "Tar archive command exit code: $TAR_EXIT_CODE"
log_message "Tar archive output: $TAR_OUTPUT"

if [[ $TAR_EXIT_CODE -eq 0 ]]; then
    # Verify the tar file exists and is not empty
    TAR_CHECK=$(kubectl exec -n "$NAMESPACE" "$POD_NAME" -- sh -c "test -s '$POD_BITNAMI_TAR' && echo 'exists' || echo 'missing'" 2>>"$LOG_FILE")
    log_message "Tar file check result: $TAR_CHECK"
    if [[ "$TAR_CHECK" == "exists" ]]; then
        BITNAMI_SIZE=$(kubectl exec -n "$NAMESPACE" "$POD_NAME" -- sh -c "du -h '$POD_BITNAMI_TAR' | cut -f1" 2>>"$LOG_FILE")
        echo -e "${GREEN}✓ Successfully created /bitnami archive (size: $BITNAMI_SIZE)${NC}"
        log_message "SUCCESS: /bitnami archive created (size: $BITNAMI_SIZE)"
    else
        echo -e "${RED}✗ /bitnami folder archive is empty or missing${NC}"
        log_message "ERROR: /bitnami folder archive is empty or missing"
        kubectl exec -n "$NAMESPACE" "$POD_NAME" -- rm -rf "$POD_BACKUP_DIR" 2>>"$LOG_FILE" || true
        exit 1
    fi
else
    echo -e "${RED}✗ Failed to create /bitnami archive${NC}"
    log_message "ERROR: Failed to create /bitnami archive"
    log_message "Error output: $TAR_OUTPUT"
    kubectl exec -n "$NAMESPACE" "$POD_NAME" -- rm -rf "$POD_BACKUP_DIR" 2>>"$LOG_FILE" || true
    exit 1
fi

# Step 4: Compress both files together in pod
echo -e "${CYAN}Step 4: Compressing backup files...${NC}"
log_message "Step 4: Compressing backup files"
COMPRESS_OUTPUT=$(kubectl exec -n "$NAMESPACE" "$POD_NAME" -- sh -c "cd '$POD_BACKUP_DIR' && tar czf '$POD_FINAL_BACKUP' mysql-dump.sql bitnami-folder.tar 2>&1")
COMPRESS_EXIT_CODE=$?
log_message "Compress command exit code: $COMPRESS_EXIT_CODE"
log_message "Compress output: $COMPRESS_OUTPUT"

if [[ $COMPRESS_EXIT_CODE -eq 0 ]]; then
    # Verify the final backup exists
    BACKUP_CHECK=$(kubectl exec -n "$NAMESPACE" "$POD_NAME" -- sh -c "test -s '$POD_FINAL_BACKUP' && echo 'exists' || echo 'missing'" 2>>"$LOG_FILE")
    log_message "Final backup file check result: $BACKUP_CHECK"
    if [[ "$BACKUP_CHECK" == "exists" ]]; then
        BACKUP_SIZE=$(kubectl exec -n "$NAMESPACE" "$POD_NAME" -- sh -c "du -h '$POD_FINAL_BACKUP' | cut -f1" 2>>"$LOG_FILE")
        echo -e "${GREEN}✓ Successfully compressed backup (size: $BACKUP_SIZE)${NC}"
        log_message "SUCCESS: Backup compressed successfully (size: $BACKUP_SIZE)"
    else
        echo -e "${RED}✗ Final backup file is empty or missing${NC}"
        log_message "ERROR: Final backup file is empty or missing"
        kubectl exec -n "$NAMESPACE" "$POD_NAME" -- rm -rf "$POD_BACKUP_DIR" 2>>"$LOG_FILE" || true
        exit 1
    fi
else
    echo -e "${RED}✗ Failed to compress backup files${NC}"
    log_message "ERROR: Failed to compress backup files"
    log_message "Error output: $COMPRESS_OUTPUT"
    kubectl exec -n "$NAMESPACE" "$POD_NAME" -- rm -rf "$POD_BACKUP_DIR" 2>>"$LOG_FILE" || true
    exit 1
fi

# Step 5: Copy backup file from pod to job container (worker)
echo -e "${CYAN}Step 5: Copying backup file to job container...${NC}"
log_message "Step 5: Copying backup file to job container"

# Create local backup directory in job container
LOCAL_BACKUP_DIR="/tmp/wordpress-backup-local"
mkdir -p "$LOCAL_BACKUP_DIR"
LOCAL_BACKUP_FILE="${LOCAL_BACKUP_DIR}/${BACKUP_FILENAME}"

# Copy file from pod to job container
COPY_OUTPUT=$(kubectl cp "$NAMESPACE/$POD_NAME:$POD_FINAL_BACKUP" "$LOCAL_BACKUP_FILE" 2>&1)
COPY_EXIT_CODE=$?
log_message "Copy command exit code: $COPY_EXIT_CODE"
log_message "Copy output: $COPY_OUTPUT"

if [[ $COPY_EXIT_CODE -eq 0 ]]; then
    # Verify the copied file exists
    if [[ -f "$LOCAL_BACKUP_FILE" && -s "$LOCAL_BACKUP_FILE" ]]; then
        LOCAL_BACKUP_SIZE=$(du -h "$LOCAL_BACKUP_FILE" | cut -f1)
        echo -e "${GREEN}✓ Successfully copied backup to job container (size: $LOCAL_BACKUP_SIZE)${NC}"
        log_message "SUCCESS: Backup copied to job container (size: $LOCAL_BACKUP_SIZE)"
    else
        echo -e "${RED}✗ Copied backup file is empty or missing${NC}"
        log_message "ERROR: Copied backup file is empty or missing"
        kubectl exec -n "$NAMESPACE" "$POD_NAME" -- rm -rf "$POD_BACKUP_DIR" 2>>"$LOG_FILE" || true
        rm -rf "$LOCAL_BACKUP_DIR" 2>>"$LOG_FILE" || true
        exit 1
    fi
else
    echo -e "${RED}✗ Failed to copy backup file from pod${NC}"
    echo -e "${RED}Error output:${NC}"
    echo "$COPY_OUTPUT"
    log_message "ERROR: Failed to copy backup file from pod"
    log_message "Error output: $COPY_OUTPUT"
    kubectl exec -n "$NAMESPACE" "$POD_NAME" -- rm -rf "$POD_BACKUP_DIR" 2>>"$LOG_FILE" || true
    exit 1
fi

# Step 6: Upload to S3 from job container (worker)
echo -e "${CYAN}Step 6: Uploading backup to S3 from job container...${NC}"
log_message "Step 6: Uploading backup to S3 from job container"

# Determine S3 path (use backups/tenant-id/ if tenant_id is provided, otherwise just backups/)
S3_PATH="s3://${AWS_BUCKET}/${TENANT_ID}/backups/${BACKUP_FILENAME}"
log_message "S3 upload path: $S3_PATH"
log_message "S3 Command: aws s3 cp '${LOCAL_BACKUP_FILE}' '${S3_PATH}' --region '${AWS_DEFAULT_REGION}'"

# Upload using AWS CLI from job container (worker has AWS CLI)
export AWS_ACCESS_KEY_ID="$AWS_ACCESS_KEY_ID"
export AWS_SECRET_ACCESS_KEY="$AWS_SECRET_ACCESS_KEY"
export AWS_DEFAULT_REGION="$AWS_DEFAULT_REGION"

# Execute AWS CLI command - output goes directly to stdout/stderr so errors are immediately visible
echo -e "${CYAN}Uploading to S3: $S3_PATH${NC}"
log_message "Uploading to S3: $S3_PATH"
log_message "S3 Command: aws s3 cp '$LOCAL_BACKUP_FILE' '$S3_PATH' --region '$AWS_DEFAULT_REGION'"

# Execute command directly (not in subshell) so errors are immediately visible
# Use tee to both display and log the output
aws s3 cp "$LOCAL_BACKUP_FILE" "$S3_PATH" --region "$AWS_DEFAULT_REGION" 2>&1 | tee -a "$LOG_FILE"
UPLOAD_EXIT_CODE=${PIPESTATUS[0]}

if [[ $UPLOAD_EXIT_CODE -eq 0 ]]; then
    echo -e "${GREEN}✓ Successfully uploaded backup to S3${NC}"
    echo -e "${GREEN}  S3 Path: $S3_PATH${NC}"
    log_message "SUCCESS: Backup uploaded to S3 successfully"
    log_message "S3 Path: $S3_PATH"
else
    echo -e "${RED}✗ Failed to upload backup to S3 (exit code: $UPLOAD_EXIT_CODE)${NC}"
    log_message "ERROR: Failed to upload backup to S3 (exit code: $UPLOAD_EXIT_CODE)"
    kubectl exec -n "$NAMESPACE" "$POD_NAME" -- rm -rf "$POD_BACKUP_DIR" 2>>"$LOG_FILE" || true
    rm -rf "$LOCAL_BACKUP_DIR" 2>>"$LOG_FILE" || true
    exit 1
fi

# Step 7: Clean up temporary files
echo -e "${CYAN}Step 7: Cleaning up temporary files...${NC}"
log_message "Step 7: Cleaning up temporary files"

# Clean up files in WordPress pod
POD_CLEANUP_OUTPUT=$(kubectl exec -n "$NAMESPACE" "$POD_NAME" -- rm -rf "$POD_BACKUP_DIR" 2>&1)
POD_CLEANUP_EXIT_CODE=$?
log_message "Pod cleanup command exit code: $POD_CLEANUP_EXIT_CODE"
log_message "Pod cleanup output: $POD_CLEANUP_OUTPUT"

if [[ $POD_CLEANUP_EXIT_CODE -eq 0 ]]; then
    echo -e "${GREEN}✓ Cleaned up temporary files in WordPress pod${NC}"
    log_message "SUCCESS: Cleaned up temporary files in WordPress pod"
else
    echo -e "${YELLOW}Warning: Failed to clean up temporary files in WordPress pod${NC}"
    log_message "WARNING: Failed to clean up temporary files in WordPress pod"
    log_message "Pod cleanup error: $POD_CLEANUP_OUTPUT"
fi

# Clean up files in job container (worker)
LOCAL_CLEANUP_OUTPUT=$(rm -rf "$LOCAL_BACKUP_DIR" 2>&1)
LOCAL_CLEANUP_EXIT_CODE=$?
log_message "Local cleanup command exit code: $LOCAL_CLEANUP_EXIT_CODE"
log_message "Local cleanup output: $LOCAL_CLEANUP_OUTPUT"

if [[ $LOCAL_CLEANUP_EXIT_CODE -eq 0 ]]; then
    echo -e "${GREEN}✓ Cleaned up temporary files in job container${NC}"
    log_message "SUCCESS: Cleaned up temporary files in job container"
else
    echo -e "${YELLOW}Warning: Failed to clean up temporary files in job container${NC}"
    log_message "WARNING: Failed to clean up temporary files in job container"
    log_message "Local cleanup error: $LOCAL_CLEANUP_OUTPUT"
fi

echo ""
echo -e "${GREEN}✓ Backup completed successfully!${NC}"
echo -e "${GREEN}  Backup file: $BACKUP_FILENAME${NC}"
echo -e "${GREEN}  S3 Location: $S3_PATH${NC}"
echo -e "${GREEN}  Total size: $LOCAL_BACKUP_SIZE${NC}"
echo -e "${GREEN}  Log file: $LOG_FILE${NC}"
log_message "Backup completed successfully!"
log_message "Backup file: $BACKUP_FILENAME"
log_message "S3 Location: $S3_PATH"
log_message "Total size: $LOCAL_BACKUP_SIZE"
