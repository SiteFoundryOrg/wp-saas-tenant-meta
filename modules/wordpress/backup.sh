#!/bin/bash

# WordPress Backup Script
# This script creates a backup of WordPress by:
# 1. Exporting MySQL database using wp db export
# 2. Copying /bitnami folder
# 3. Compressing both together
# 4. Uploading to S3
# Designed for use in Kubernetes Jobs - reads configuration from environment variables

set -euo pipefail

# =============================================================================
# CONSTANTS AND CONFIGURATION
# =============================================================================

# Color definitions (optimized for dark backgrounds)
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly CYAN='\033[1;36m'
readonly NC='\033[0m'

# Backup paths and configuration
readonly LOG_DIR="/tmp/wordpress-backup-logs"
readonly LOCAL_BACKUP_DIR="/tmp/wordpress-backup-local"
readonly POD_BACKUP_DIR="/tmp/wordpress-backup"
readonly TIMESTAMP=$(date +%Y%m%d-%H%M%S)
readonly LOG_FILE="${LOG_DIR}/backup-${TIMESTAMP}.log"
readonly BACKUP_FILENAME="backup-${TIMESTAMP}.tar.gz"

# Pod backup file paths
readonly POD_MYSQL_DUMP="${POD_BACKUP_DIR}/mysql-dump.sql"
readonly POD_BITNAMI_TAR="${POD_BACKUP_DIR}/bitnami-folder.tar"
readonly POD_FINAL_BACKUP="${POD_BACKUP_DIR}/${BACKUP_FILENAME}"

# Local backup file paths
readonly LOCAL_BACKUP_FILE="${LOCAL_BACKUP_DIR}/${BACKUP_FILENAME}"

# =============================================================================
# UTILITY FUNCTIONS
# =============================================================================

# Function to log messages with timestamp
log_message() {
    local message="$1"
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $message" | tee -a "$LOG_FILE"
}

# Function to print colored error messages and exit
error_exit() {
    local message="$1"
    local exit_code="${2:-1}"
    echo -e "${RED}✗ $message${NC}"
    log_message "ERROR: $message"
    exit "$exit_code"
}

# Function to print colored success messages
success_message() {
    local message="$1"
    echo -e "${GREEN}✓ $message${NC}"
    log_message "SUCCESS: $message"
}

# Function to print colored warning messages
warning_message() {
    local message="$1"
    echo -e "${YELLOW}Warning: $message${NC}"
    log_message "WARNING: $message"
}

# Function to print colored info messages
info_message() {
    local message="$1"
    echo -e "${CYAN}$message${NC}"
}

# =============================================================================
# VALIDATION FUNCTIONS
# =============================================================================

# Function to validate required environment variables
validate_environment() {
    local required_vars=(
        "NAMESPACE"
        "AWS_ACCESS_KEY_ID" 
        "AWS_SECRET_ACCESS_KEY"
        "AWS_BUCKET"
        "AWS_DEFAULT_REGION"
    )
    
    for var in "${required_vars[@]}"; do
        if [[ -z "${!var:-}" ]]; then
            error_exit "$var environment variable must be set"
        fi
    done
    
    # Check if kubectl is available
    if ! command -v kubectl &> /dev/null; then
        error_exit "kubectl is not installed or not in PATH"
    fi
}

# Function to validate namespace exists
validate_namespace() {
    local namespace="$1"
    if ! kubectl get namespace "$namespace" &>> "$LOG_FILE"; then
        error_exit "Namespace '$namespace' does not exist"
    fi
}

# =============================================================================
# WORDPRESS CACHE MANAGEMENT
# =============================================================================

# Function to clear WordPress cache before backup
clear_wordpress_cache() {
    local pod_name="$1"
    local namespace="$2"

    if [[ -z "$pod_name" || -z "$namespace" ]]; then
        error_exit "POD_NAME and NAMESPACE must be provided for cache clearing"
    fi

    info_message "[INFO] Clearing WordPress cache in pod '$pod_name'..."

    kubectl exec -n "$namespace" "$pod_name" -- wp cache flush 2>>"$LOG_FILE"
    success_message "WordPress cache flushed successfully"
    # Clear wp-content/cache directory
    kubectl exec -n "$namespace" "$pod_name" -- sh -c \
        'CACHE_DIR="/bitnami/wordpress/wp-content/cache"
         if [ -d "$CACHE_DIR" ] && [ "$(basename "$CACHE_DIR")" = "cache" ]; then
             find "$CACHE_DIR" -mindepth 1 -maxdepth 1 -exec rm -rf {} + 2>/dev/null || true
         fi' \
        || warning_message "wp-content/cache cleanup failed, continuing"

    # Clear wp-content/uploads/cache directory
    kubectl exec -n "$namespace" "$pod_name" -- sh -c \
        'UPLOADS_CACHE_DIR="/bitnami/wordpress/wp-content/uploads/cache"
         if [ -d "$UPLOADS_CACHE_DIR" ] && [ "$(basename "$UPLOADS_CACHE_DIR")" = "cache" ]; then
             find "$UPLOADS_CACHE_DIR" -mindepth 1 -maxdepth 1 -exec rm -rf {} + 2>/dev/null || true
         fi' \
        || warning_message "uploads/cache cleanup failed, continuing"

    success_message "WordPress cache cleared successfully"
}

# =============================================================================
# POD DISCOVERY AND VALIDATION
# =============================================================================

# Function to find WordPress pod in namespace
find_wordpress_pod() {
    local namespace="$1"
    local pods=""
    
    info_message "Searching for WordPress pods in namespace '$namespace'..." >&2
    
    # Try to find pods with WordPress label
    pods=$(kubectl get pods -n "$namespace" -l app.kubernetes.io/name=wordpress -o jsonpath='{.items[*].metadata.name}' 2>>"$LOG_FILE" || echo "")
    
    # If not found, try name pattern matching
    if [[ -z "$pods" ]]; then
        pods=$(kubectl get pods -n "$namespace" -o jsonpath='{.items[?(@.metadata.name=~"wordpress.*")].metadata.name}' 2>>"$LOG_FILE" || echo "")
    fi
    
    # If still not found, get all pods
    if [[ -z "$pods" ]]; then
        warning_message "No WordPress-labeled pods found, listing all pods" >&2
        pods=$(kubectl get pods -n "$namespace" -o jsonpath='{.items[*].metadata.name}' 2>>"$LOG_FILE")
        if [[ -z "$pods" ]]; then
            error_exit "No pods found in namespace '$namespace'"
        fi
    fi
    
    # Convert to array and select first pod
    IFS=' ' read -ra pod_array <<< "$pods"
    if [[ ${#pod_array[@]} -eq 0 ]]; then
        error_exit "No pods found"
    fi
    
    local selected_pod="${pod_array[0]}"
    if [[ ${#pod_array[@]} -gt 1 ]]; then
        warning_message "Found ${#pod_array[@]} pod(s), automatically selecting the first one: $selected_pod" >&2
    else
        success_message "Found pod: $selected_pod" >&2
    fi
    
    echo "$selected_pod"
}

# Function to validate pod status
validate_pod() {
    local pod_name="$1"
    local namespace="$2"
    
    # Check if pod exists
    if ! kubectl get pod "$pod_name" -n "$namespace" &>> "$LOG_FILE"; then
        cleanup_pod_files "$namespace" "$pod_name" 2>/dev/null || true
        error_exit "Pod '$pod_name' does not exist in namespace '$namespace'"
    fi
    
    # Check pod status
    local pod_status
    pod_status=$(kubectl get pod "$pod_name" -n "$namespace" -o jsonpath='{.status.phase}' 2>>"$LOG_FILE")
    if [[ "$pod_status" != "Running" ]]; then
        warning_message "Pod status is '$pod_status', commands may not execute properly"
    fi
}

# =============================================================================
# BACKUP OPERATIONS
# =============================================================================

# Function to execute command in pod with error handling
execute_pod_command() {
    local namespace="$1"
    local pod_name="$2"
    local command="$3"
    local step_name="$4"
    
    log_message "$step_name: Executing command in pod" >&2
    log_message "Command: $command" >&2
    
    local output
    local exit_code
    output=$(kubectl exec -n "$namespace" "$pod_name" -- sh -c "$command" 2>&1)
    exit_code=$?
    
    log_message "$step_name command exit code: $exit_code" >&2
    log_message "$step_name output: $output" >&2
    
    if [[ $exit_code -ne 0 ]]; then
        echo -e "${RED}✗ $step_name failed${NC}" >&2
        echo -e "${RED}Error output:${NC}" >&2
        echo "$output" >&2
        log_message "ERROR: $step_name failed" >&2
        log_message "Error output: $output" >&2
        cleanup_pod_files "$namespace" "$pod_name"
        exit 1
    fi
}

# Function to verify file exists and get size
verify_file_and_get_size() {
    local namespace="$1"
    local pod_name="$2" 
    local file_path="$3"
    local step_name="$4"
    
    local file_check
    file_check=$(kubectl exec -n "$namespace" "$pod_name" -- sh -c "test -s '$file_path' && echo 'exists' || echo 'missing'" 2>>"$LOG_FILE")
    log_message "$step_name file check result: $file_check" >&2
    
    if [[ "$file_check" != "exists" ]]; then
        error_exit "$step_name file is empty or missing"
    fi
    
    local file_size
    file_size=$(kubectl exec -n "$namespace" "$pod_name" -- sh -c "du -h '$file_path' | cut -f1" 2>>"$LOG_FILE")
    echo "$file_size"
}

# Function to create backup directory in pod
create_backup_directory() {
    local namespace="$1"
    local pod_name="$2"
    
    info_message "Step 1: Creating backup directory in pod..."
    log_message "Step 1: Creating backup directory in pod"
    
    if kubectl exec -n "$namespace" "$pod_name" -- mkdir -p "$POD_BACKUP_DIR" 2>>"$LOG_FILE"; then
        success_message "Backup directory created"
    else
        error_exit "Failed to create backup directory in pod"
    fi
}

# Function to export MySQL database
export_database() {
    local namespace="$1"
    local pod_name="$2"
    
    info_message "Step 2: Exporting MySQL database..."
    log_message "Step 2: Exporting MySQL database"
    
    execute_pod_command "$namespace" "$pod_name" "wp db export '$POD_MYSQL_DUMP' --allow-root" "Database export"
    
    local dump_size
    dump_size=$(verify_file_and_get_size "$namespace" "$pod_name" "$POD_MYSQL_DUMP" "Database export")
    success_message "Successfully exported database (size: $dump_size)"
}

# Function to create bitnami folder archive
create_bitnami_archive() {
    local namespace="$1"
    local pod_name="$2"
    
    info_message "Step 3: Creating archive of /bitnami folder..."
    log_message "Step 3: Creating archive of /bitnami folder"
    
    execute_pod_command "$namespace" "$pod_name" "tar cf '$POD_BITNAMI_TAR' -C / bitnami" "Tar archive"
    
    local bitnami_size
    bitnami_size=$(verify_file_and_get_size "$namespace" "$pod_name" "$POD_BITNAMI_TAR" "/bitnami folder archive")
    success_message "Successfully created /bitnami archive (size: $bitnami_size)"
}

# Function to compress backup files
compress_backup_files() {
    local namespace="$1"
    local pod_name="$2"
    
    info_message "Step 4: Compressing backup files..."
    log_message "Step 4: Compressing backup files"
    
    execute_pod_command "$namespace" "$pod_name" "cd '$POD_BACKUP_DIR' && tar czf '$POD_FINAL_BACKUP' mysql-dump.sql bitnami-folder.tar" "Compress"
    
    local backup_size
    backup_size=$(verify_file_and_get_size "$namespace" "$pod_name" "$POD_FINAL_BACKUP" "Final backup")
    success_message "Successfully compressed backup (size: $backup_size)"
    
    echo "$backup_size"
}

# Function to copy backup from pod to job container
copy_backup_to_local() {
    local namespace="$1"
    local pod_name="$2"
    
    info_message "Step 5: Copying backup file to job container..."
    log_message "Step 5: Copying backup file to job container"
    
    # Create local backup directory
    mkdir -p "$LOCAL_BACKUP_DIR"
    
    # Copy file from pod to job container
    local copy_output
    local copy_exit_code
    copy_output=$(kubectl cp "$namespace/$pod_name:$POD_FINAL_BACKUP" "$LOCAL_BACKUP_FILE" 2>&1)
    copy_exit_code=$?
    
    log_message "Copy command exit code: $copy_exit_code"
    log_message "Copy output: $copy_output"
    
    if [[ $copy_exit_code -eq 0 ]]; then
        # Verify the copied file exists
        if [[ -f "$LOCAL_BACKUP_FILE" && -s "$LOCAL_BACKUP_FILE" ]]; then
            local local_backup_size
            local_backup_size=$(du -h "$LOCAL_BACKUP_FILE" | cut -f1)
            success_message "Successfully copied backup to job container (size: $local_backup_size)"
            echo "$local_backup_size"
        else
            error_exit "Copied backup file is empty or missing"
        fi
    else
        echo -e "${RED}✗ Failed to copy backup file from pod${NC}"
        echo -e "${RED}Error output:${NC}"
        echo "$copy_output"
        log_message "ERROR: Failed to copy backup file from pod"
        log_message "Error output: $copy_output"
        cleanup_pod_files "$namespace" "$pod_name"
        exit 1
    fi
}

# Function to upload backup to S3
upload_to_s3() {
    local backup_size="$1"
    
    info_message "Step 6: Uploading backup to S3 from job container..."
    log_message "Step 6: Uploading backup to S3 from job container"
    
    # Set S3 path
    local s3_path="s3://${AWS_BUCKET}/backup/${BACKUP_FILENAME}"
    log_message "S3 upload path: $s3_path"
    log_message "S3 Command: aws s3 cp '$LOCAL_BACKUP_FILE' '$s3_path' --region '$AWS_DEFAULT_REGION'"
    
    # Set AWS environment variables
    export AWS_ACCESS_KEY_ID="$AWS_ACCESS_KEY_ID"
    export AWS_SECRET_ACCESS_KEY="$AWS_SECRET_ACCESS_KEY"
    export AWS_DEFAULT_REGION="$AWS_DEFAULT_REGION"
    
    # Upload to S3
    info_message "Uploading to S3: $s3_path"
    log_message "Uploading to S3: $s3_path"
    
    aws s3 cp "$LOCAL_BACKUP_FILE" "$s3_path" --region "$AWS_DEFAULT_REGION" 2>&1 | tee -a "$LOG_FILE"
    local upload_exit_code=${PIPESTATUS[0]}
    
    if [[ $upload_exit_code -eq 0 ]]; then
        success_message "Successfully uploaded backup to S3"
        echo -e "${GREEN}  S3 Path: $s3_path${NC}"
        log_message "SUCCESS: Backup uploaded to S3 successfully"
        log_message "S3 Path: $s3_path"
        echo "$s3_path"
    else
        error_exit "Failed to upload backup to S3 (exit code: $upload_exit_code)"
    fi
}

# =============================================================================
# CLEANUP FUNCTIONS
# =============================================================================

# Function to cleanup files in pod
cleanup_pod_files() {
    local namespace="$1"
    local pod_name="$2"
    
    local pod_cleanup_output
    local pod_cleanup_exit_code
    pod_cleanup_output=$(kubectl exec -n "$namespace" "$pod_name" -- rm -rf "$POD_BACKUP_DIR" 2>&1)
    pod_cleanup_exit_code=$?
    
    log_message "Pod cleanup command exit code: $pod_cleanup_exit_code"
    log_message "Pod cleanup output: $pod_cleanup_output"
    
    if [[ $pod_cleanup_exit_code -eq 0 ]]; then
        success_message "Cleaned up temporary files in WordPress pod"
    else
        warning_message "Failed to clean up temporary files in WordPress pod"
        log_message "Pod cleanup error: $pod_cleanup_output"
    fi
}

# Function to cleanup local files
cleanup_local_files() {
    local local_cleanup_output
    local local_cleanup_exit_code
    local_cleanup_output=$(rm -rf "$LOCAL_BACKUP_DIR" 2>&1)
    local_cleanup_exit_code=$?
    
    log_message "Local cleanup command exit code: $local_cleanup_exit_code"
    log_message "Local cleanup output: $local_cleanup_output"
    
    if [[ $local_cleanup_exit_code -eq 0 ]]; then
        success_message "Cleaned up temporary files in job container"
    else
        warning_message "Failed to clean up temporary files in job container"
        log_message "Local cleanup error: $local_cleanup_output"
    fi
}

# Function to perform complete cleanup
perform_cleanup() {
    local namespace="$1"
    local pod_name="$2"
    
    info_message "Step 7: Cleaning up temporary files..."
    log_message "Step 7: Cleaning up temporary files"
    
    cleanup_pod_files "$namespace" "$pod_name"
    cleanup_local_files
}

# =============================================================================
# MAIN EXECUTION
# =============================================================================

main() {
    # Read configuration from environment variables
    local namespace="${NAMESPACE:-}"
    local aws_access_key_id="${AWS_ACCESS_KEY_ID:-}"
    local aws_secret_access_key="${AWS_SECRET_ACCESS_KEY:-}"
    local aws_bucket="${AWS_BUCKET:-}"
    local aws_default_region="${AWS_DEFAULT_REGION:-}"
    local db_name="${DB_NAME:-}"
    
    # Setup logging
    mkdir -p "$LOG_DIR"
    log_message "Log file: $LOG_FILE"
    
    # Validate environment and prerequisites
    validate_environment
    validate_namespace "$namespace"
    
    # Find and validate WordPress pod
    local pod_name
    pod_name=$(find_wordpress_pod "$namespace")
    if [[ -z "$pod_name" ]]; then
        error_exit "Failed to find WordPress pod in namespace '$namespace'"
    fi
    validate_pod "$pod_name" "$namespace"
    
    # Clear WordPress cache before backup
    clear_wordpress_cache "$pod_name" "$namespace"
    
    # Display configuration summary
    echo ""
    info_message "Configuration Summary:"
    echo -e "  Namespace: $namespace"
    echo -e "  Pod: $pod_name"
    echo -e "  S3 Bucket: $aws_bucket"
    echo -e "  Region: $aws_default_region"
    echo -e "  Backup Filename: $BACKUP_FILENAME"
    echo ""

    # Execute backup steps
    create_backup_directory "$namespace" "$pod_name"
    export_database "$namespace" "$pod_name"  
    create_bitnami_archive "$namespace" "$pod_name"
    local backup_size
    backup_size=$(compress_backup_files "$namespace" "$pod_name")
    local local_backup_size
    local_backup_size=$(copy_backup_to_local "$namespace" "$pod_name")
    local s3_path
    s3_path=$(upload_to_s3 "$local_backup_size")
    
    # Cleanup temporary files
    perform_cleanup "$namespace" "$pod_name"
    
    # Display success summary
    echo ""
    success_message "Backup completed successfully!"
    echo -e "${GREEN}  Backup file: $BACKUP_FILENAME${NC}"
    echo -e "${GREEN}  S3 Location: $s3_path${NC}"
    echo -e "${GREEN}  Total size: $local_backup_size${NC}"
    echo -e "${GREEN}  Log file: $LOG_FILE${NC}"
    log_message "Backup completed successfully!"
    log_message "Backup file: $BACKUP_FILENAME"
    log_message "S3 Location: $s3_path"
    log_message "Total size: $local_backup_size"
}

# Execute main function
main "$@"
