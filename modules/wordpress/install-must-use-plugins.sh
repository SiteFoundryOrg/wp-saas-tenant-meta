#!/bin/bash

# WordPress S3 Offload Media Plugin Installation Script
# This script installs the S3 Offload Media plugin to WordPress by:
# 1. Downloading the plugin from GitHub releases
# 2. Copying it to the WordPress pod's plugins directory
# 3. Activating the plugin using WP-CLI
# 4. Setting proper permissions
# Designed for use in Kubernetes Jobs - reads configuration from environment variables

set -euo pipefail

# Color definitions (optimized for dark backgrounds)
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[1;36m'  # Bright cyan for dark backgrounds
NC='\033[0m' # No Color

echo -e "${CYAN}Starting WordPress S3 Offload Media plugin installation and activation...${NC}"

# Read configuration from environment variables
NAMESPACE="${NAMESPACE:-}"
GITHUB_PERSONAL_ACCESS_TOKEN="${GITHUB_PERSONAL_ACCESS_TOKEN:-}"
REDIS_HOST="${REDIS_HOST:-}"

# Check if namespace is provided
if [[ -z "$NAMESPACE" ]]; then
    echo -e "${RED}Error: NAMESPACE environment variable must be set${NC}"
    exit 1
fi

# Check if GitHub token is provided
if [[ -z "$GITHUB_PERSONAL_ACCESS_TOKEN" ]]; then
    echo -e "${RED}Error: GITHUB_PERSONAL_ACCESS_TOKEN environment variable must be set${NC}"
    exit 1
fi

# Check if Redis host is provided
if [[ -z "$REDIS_HOST" ]]; then
    echo -e "${RED}Error: REDIS_HOST environment variable must be set${NC}"
    exit 1
fi


# Check if kubectl is available
if ! command -v kubectl &> /dev/null; then
    echo -e "${RED}Error: kubectl is not installed or not in PATH${NC}"
    exit 1
fi

# Setup log file early (before any kubectl commands)
LOG_DIR="/tmp/offload-media-install-logs"
mkdir -p "$LOG_DIR"
TIMESTAMP=$(date +%Y%m%d-%H%M%S)
LOG_FILE="${LOG_DIR}/install-${TIMESTAMP}.log"

# Function to log messages
log_message() {
    local message="$1"
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $message" | tee -a "$LOG_FILE"
}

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

# Paths inside the pod and job container
POD_PLUGINS_DIR="/bitnami/wordpress/wp-content/plugins"
POD_MU_PLUGINS_DIR="/bitnami/wordpress/wp-content/mu-plugins"
POD_TEMP_DIR="/tmp/offload-media-install"
LOCAL_TEMP_DIR="/tmp/offload-media-local"

echo ""
echo -e "${CYAN}Configuration Summary:${NC}"
echo -e "  Namespace: $NAMESPACE"
echo -e "  Pod: $POD_NAME"
echo -e "  Plugin Directory: $POD_PLUGINS_DIR"
echo ""

# Create local temporary directory in job container
echo -e "${CYAN}Step 1: Setting up temporary directories...${NC}"
log_message "Step 1: Setting up temporary directories"
mkdir -p "$LOCAL_TEMP_DIR"
cd "$LOCAL_TEMP_DIR"

# Create temporary directory in pod
if kubectl exec -n "$NAMESPACE" "$POD_NAME" -- mkdir -p "$POD_TEMP_DIR" 2>>"$LOG_FILE"; then
    echo -e "${GREEN}✓ Temporary directories created${NC}"
    log_message "SUCCESS: Temporary directories created"
else
    echo -e "${RED}✗ Failed to create temporary directory in pod${NC}"
    log_message "ERROR: Failed to create temporary directory in pod"
    exit 1
fi

# Create plugins directory in pod if it doesn't exist
echo -e "${CYAN}Step 2: Ensuring plugins directory exists in pod...${NC}"
log_message "Step 2: Ensuring plugins directory exists in pod"
if kubectl exec -n "$NAMESPACE" "$POD_NAME" -- mkdir -p "$POD_PLUGINS_DIR" 2>>"$LOG_FILE"; then
    echo -e "${GREEN}✓ plugins directory ready: $POD_PLUGINS_DIR${NC}"
    log_message "SUCCESS: plugins directory ready"
else
    echo -e "${RED}✗ Failed to create plugins directory in pod${NC}"
    log_message "ERROR: Failed to create plugins directory in pod"
    exit 1
fi


# Function to install must-use plugins
install_must_use_plugins() {
    echo ""
    echo -e "${CYAN}Installing Must-Use Plugins...${NC}"
    log_message "Starting Must-Use Plugins installation"

    # Check if BASE64_PROTECT_PLUGINS_PHP_FILE_CONTENT is provided
    if [[ -n "${BASE64_PROTECT_PLUGINS_PHP_FILE_CONTENT:-}" ]]; then
        echo -e "${CYAN}Installing protect-plugins.php to mu-plugins...${NC}"
        log_message "Installing protect-plugins.php to mu-plugins"

        # Create mu-plugins directory if it doesn't exist
        MU_PLUGINS_CREATE_OUTPUT=$(kubectl exec -n "$NAMESPACE" "$POD_NAME" -- mkdir -p "$POD_MU_PLUGINS_DIR" 2>&1)
        MU_PLUGINS_CREATE_EXIT_CODE=$?

        if [[ $MU_PLUGINS_CREATE_EXIT_CODE -eq 0 ]]; then
            echo -e "${GREEN}✓ mu-plugins directory created/verified${NC}"
            log_message "SUCCESS: mu-plugins directory created/verified"
        else
            echo -e "${RED}Error: Failed to create mu-plugins directory${NC}"
            log_message "ERROR: Failed to create mu-plugins directory"
            log_message "Directory creation error: $MU_PLUGINS_CREATE_OUTPUT"
            exit 1
        fi

        # Install protect-plugins.php
        PROTECT_PLUGINS_OUTPUT=$(kubectl exec -i -n "$NAMESPACE" "$POD_NAME" -- sh -c "
            echo '$BASE64_PROTECT_PLUGINS_PHP_FILE_CONTENT' | base64 -d > '$POD_MU_PLUGINS_DIR/protect-plugins.php'
        " 2>&1)
        PROTECT_PLUGINS_EXIT_CODE=$?

        if [[ $PROTECT_PLUGINS_EXIT_CODE -eq 0 ]]; then
            echo -e "${GREEN}✓ protect-plugins.php installed successfully${NC}"
            log_message "SUCCESS: protect-plugins.php installed successfully"
        else
            echo -e "${RED}Error: Failed to install protect-plugins.php${NC}"
            log_message "ERROR: Failed to install protect-plugins.php"
            log_message "Installation error: $PROTECT_PLUGINS_OUTPUT"
            exit 1
        fi

        # Set proper permissions for the mu-plugin file
        PERMISSIONS_OUTPUT=$(kubectl exec -n "$NAMESPACE" "$POD_NAME" -- chmod 644 "$POD_MU_PLUGINS_DIR/protect-plugins.php" 2>&1)
        PERMISSIONS_EXIT_CODE=$?

        if [[ $PERMISSIONS_EXIT_CODE -eq 0 ]]; then
            echo -e "${GREEN}✓ Permissions set for protect-plugins.php${NC}"
            log_message "SUCCESS: Permissions set for protect-plugins.php"
        else
            echo -e "${YELLOW}Warning: Could not set permissions for protect-plugins.php${NC}"
            log_message "WARNING: Could not set permissions for protect-plugins.php"
            log_message "Permissions output: $PERMISSIONS_OUTPUT"
        fi

        echo -e "${GREEN}✓ protect-plugins.php installed to mu-plugins successfully!${NC}"
        log_message "protect-plugins.php installed to mu-plugins successfully"
    else
        echo -e "${YELLOW}No BASE64_PROTECT_PLUGINS_PHP_FILE_CONTENT provided, skipping protect-plugins.php installation${NC}"
        log_message "No BASE64_PROTECT_PLUGINS_PHP_FILE_CONTENT provided, skipping protect-plugins.php installation"
    fi
}



# install redis cache plugin
install_and_activate_redis_plugin() {
    local plugin_name="redis-cache"
    local plugin_slug="redis-cache"
    
    echo -e "${CYAN}Installing and activating Redis Cache plugin...${NC}"
    log_message "Installing and activating Redis Cache plugin"
    
    # Check if plugin is already activated
    if kubectl exec -n "$NAMESPACE" "$POD_NAME" -- wp plugin is-active "$plugin_slug" --allow-root 2>>"$LOG_FILE"; then
        echo -e "${GREEN}✓ Redis Cache plugin is already activated${NC}"
        log_message "SUCCESS: Redis Cache plugin is already activated"
        return 0
    fi
    
    # Check if plugin is already installed
    if kubectl exec -n "$NAMESPACE" "$POD_NAME" -- wp plugin is-installed "$plugin_slug" --allow-root 2>>"$LOG_FILE"; then
        echo -e "${YELLOW}Plugin is installed but not activated, activating...${NC}"
        log_message "Plugin is installed but not activated, activating..."
        
        # Activate the plugin
        if kubectl exec -n "$NAMESPACE" "$POD_NAME" -- wp plugin activate "$plugin_slug" --allow-root 2>>"$LOG_FILE"; then
            echo -e "${GREEN}✓ Redis Cache plugin activated successfully${NC}"
            log_message "SUCCESS: Redis Cache plugin activated successfully"
            return 0
        else
            echo -e "${RED}✗ Failed to activate Redis Cache plugin${NC}"
            log_message "ERROR: Failed to activate Redis Cache plugin"
            return 1
        fi
    fi
    
    # Plugin is not installed, install it
    echo -e "${CYAN}Installing Redis Cache plugin from WordPress.org...${NC}"
    log_message "Installing Redis Cache plugin from WordPress.org"
    
    if kubectl exec -n "$NAMESPACE" "$POD_NAME" -- wp plugin install "$plugin_slug" --activate --allow-root 2>>"$LOG_FILE"; then
        echo -e "${GREEN}✓ Redis Cache plugin installed and activated successfully${NC}"
        log_message "SUCCESS: Redis Cache plugin installed and activated successfully"
        return 0
    else
        echo -e "${RED}✗ Failed to install Redis Cache plugin${NC}"
        log_message "ERROR: Failed to install Redis Cache plugin"
        return 1
    fi
}

set_permission_for_php_config() {
    echo -e "${CYAN}Setting permission for PHP config...${NC}"
    log_message "Setting permission for PHP config"
    kubectl exec -n "$NAMESPACE" "$POD_NAME" -- chmod 644 /bitnami/wordpress/wp-config.php 2>>"$LOG_FILE"
    echo -e "${GREEN}✓ Permission for PHP config set successfully${NC}"
    log_message "SUCCESS: Permission for PHP config set successfully"
}

set_redis_host_var() {
    echo -e "${CYAN}Setting Redis host variable...${NC}"
    log_message "Setting Redis host variable"
    kubectl exec -n "$NAMESPACE" "$POD_NAME" -- wp config set WP_REDIS_HOST "$REDIS_HOST" --allow-root 2>>"$LOG_FILE"
    echo -e "${GREEN}✓ Redis host variable set successfully${NC}"
    log_message "SUCCESS: Redis host variable set successfully"
}

set_permission_for_php_config
# Call the function to install and activate Redis Cache plugin
install_and_activate_redis_plugin
# set redis host var
set_redis_host_var

disable_wp_updates() {
    echo -e "${CYAN}Disabling WP updates...${NC}"
    log_message "Disabling WP updates"
    kubectl exec -n "$NAMESPACE" "$POD_NAME" -- wp config set AUTOMATIC_UPDATER_DISABLED true --raw --type=constant
    kubectl exec -n "$NAMESPACE" "$POD_NAME" -- wp config set WP_AUTO_UPDATE_CORE false --raw --type=constant
    kubectl exec -n "$NAMESPACE" "$POD_NAME" -- wp config set DISALLOW_FILE_MODS true --raw --type=constant
    echo -e "${GREEN}✓ WP updates disabled successfully${NC}"
    log_message "SUCCESS: WP updates disabled successfully"
}

disable_wp_updates

install_s3_offload_media_plugin() {
    echo -e "${CYAN}Installing S3 Offload Media plugin...${NC}"
    # check if the plugin is already activated
    log_message "Checking if the plugin is already activated"
    if kubectl exec -n "$NAMESPACE" "$POD_NAME" -- wp plugin is-active "wp-amazon-s3-and-cloudfront" --allow-root 2>>"$LOG_FILE"; then
        echo -e "${GREEN}✓ Plugin is already activated, skipping S3 plugin installation${NC}"
        log_message "SUCCESS: Plugin is already activated, skipping S3 plugin installation"
        return 0
    fi

    # if the plugin in already there, then install

    if kubectl exec -n "$NAMESPACE" "$POD_NAME" -- test -d "$POD_PLUGINS_DIR/wp-amazon-s3-and-cloudfront" 2>/dev/null; then
        echo -e "${GREEN}✓ Plugin is already installed${NC}"
        kubectl exec -n "$NAMESPACE" "$POD_NAME" -- wp plugin activate "wp-amazon-s3-and-cloudfront" --allow-root 2>>"$LOG_FILE";
        log_message "SUCCESS: Plugin is already installed and activated"
        exit 0
    fi

    # Step 3: Download plugin in job container
    echo -e "${CYAN}Step 3: Downloading S3 Offload Media plugin...${NC}"
    log_message "Step 3: Downloading S3 Offload Media plugin"

    # Check if required tools are available in job container
    if ! command -v curl &> /dev/null; then
        echo -e "${RED}Error: curl is not available in job container${NC}"
        log_message "ERROR: curl is not available in job container"
        exit 1
    fi

    if ! command -v jq &> /dev/null; then
        echo -e "${RED}Error: jq is not available in job container${NC}"
        log_message "ERROR: jq is not available in job container"
        exit 1
    fi

    # Get release asset ID
    echo -e "${CYAN}Fetching latest release information...${NC}"
    log_message "Fetching latest release information"
    RELEASES_JSON=$(curl -s -H "Authorization: Bearer ${GITHUB_PERSONAL_ACCESS_TOKEN}" \
        -H "Accept: application/vnd.github+json" \
        https://api.github.com/repos/SiteFoundryOrg/wp-amazon-s3-and-cloudfront/releases 2>>"$LOG_FILE")

    if [[ -z "$RELEASES_JSON" ]]; then
        echo -e "${RED}✗ Failed to fetch release information${NC}"
        log_message "ERROR: Failed to fetch release information"
        exit 1
    fi

    # Extract the first ZIP asset ID from the latest release
    ASSET_ID=$(echo "$RELEASES_JSON" | jq -r '.[0].assets[] | select(.name | endswith(".zip")) | .id' | head -n 1)

    if [[ -z "$ASSET_ID" ]] || [[ "$ASSET_ID" = "null" ]]; then
        echo -e "${RED}✗ No ZIP asset found in the latest release${NC}"
        log_message "ERROR: No ZIP asset found in the latest release"
        exit 1
    fi

    echo -e "${GREEN}✓ Found asset ID: $ASSET_ID${NC}"
    log_message "SUCCESS: Found asset ID: $ASSET_ID"

    # Download ZIP asset
    ASSET_NAME=$(echo "$RELEASES_JSON" | jq -r ".[0].assets[] | select(.id == $ASSET_ID) | .name")
    echo -e "${CYAN}Downloading asset: $ASSET_NAME${NC}"
    log_message "Downloading asset: $ASSET_NAME"

    DOWNLOAD_OUTPUT=$(curl -L \
    -H "Authorization: Bearer ${GITHUB_PERSONAL_ACCESS_TOKEN}" \
    -H "Accept: application/octet-stream" \
    "https://api.github.com/repos/SiteFoundryOrg/wp-amazon-s3-and-cloudfront/releases/assets/${ASSET_ID}" \
    -o "$ASSET_NAME" 2>&1)
    DOWNLOAD_EXIT_CODE=$?

    if [[ $DOWNLOAD_EXIT_CODE -eq 0 ]] && [[ -f "$ASSET_NAME" ]] && [[ -s "$ASSET_NAME" ]]; then
        DOWNLOAD_SIZE=$(du -h "$ASSET_NAME" | cut -f1)
        echo -e "${GREEN}✓ Download completed: $ASSET_NAME (size: $DOWNLOAD_SIZE)${NC}"
        log_message "SUCCESS: Download completed: $ASSET_NAME (size: $DOWNLOAD_SIZE)"
    else
        echo -e "${RED}✗ Failed to download plugin${NC}"
        log_message "ERROR: Failed to download plugin"
        log_message "Download output: $DOWNLOAD_OUTPUT"
        exit 1
    fi

    # Step 4: Copy unzip binary to WordPress pod
    echo -e "${CYAN}Step 4: Copying unzip binary to WordPress pod...${NC}"
    log_message "Step 4: Copying unzip binary to WordPress pod"

    # Check if unzip is available in job container
    if ! command -v unzip &> /dev/null; then
        echo -e "${RED}Error: unzip is not available in job container${NC}"
        log_message "ERROR: unzip is not available in job container"
        exit 1
    fi

    # Get the path to unzip binary in job container
    UNZIP_PATH=$(which unzip)
    echo -e "${CYAN}Found unzip at: $UNZIP_PATH${NC}"
    log_message "Found unzip at: $UNZIP_PATH"

    # Copy unzip binary to WordPress pod
    POD_UNZIP_PATH="${POD_TEMP_DIR}/unzip"
    COPY_UNZIP_OUTPUT=$(kubectl cp "$UNZIP_PATH" "$NAMESPACE/$POD_NAME:$POD_UNZIP_PATH" 2>&1)
    COPY_UNZIP_EXIT_CODE=$?

    if [[ $COPY_UNZIP_EXIT_CODE -eq 0 ]]; then
        echo -e "${GREEN}✓ Unzip binary copied to WordPress pod${NC}"
        log_message "SUCCESS: Unzip binary copied to WordPress pod"
    else
        echo -e "${RED}✗ Failed to copy unzip binary to WordPress pod${NC}"
        echo -e "${RED}Error output:${NC}"
        echo "$COPY_UNZIP_OUTPUT"
        log_message "ERROR: Failed to copy unzip binary to WordPress pod"
        log_message "Copy unzip error: $COPY_UNZIP_OUTPUT"
        exit 1
    fi

    # Make unzip binary executable in WordPress pod
    CHMOD_UNZIP_OUTPUT=$(kubectl exec -n "$NAMESPACE" "$POD_NAME" -- chmod +x "$POD_UNZIP_PATH" 2>&1)
    CHMOD_UNZIP_EXIT_CODE=$?

    if [[ $CHMOD_UNZIP_EXIT_CODE -eq 0 ]]; then
        echo -e "${GREEN}✓ Unzip binary made executable in WordPress pod${NC}"
        log_message "SUCCESS: Unzip binary made executable in WordPress pod"
    else
        echo -e "${RED}✗ Failed to make unzip binary executable in WordPress pod${NC}"
        echo -e "${RED}Error output:${NC}"
        echo "$CHMOD_UNZIP_OUTPUT"
        log_message "ERROR: Failed to make unzip binary executable in WordPress pod"
        log_message "Chmod unzip error: $CHMOD_UNZIP_OUTPUT"
        exit 1
    fi

    # Step 5: Copy ZIP file to WordPress pod
    echo -e "${CYAN}Step 5: Copying ZIP file to WordPress pod...${NC}"
    log_message "Step 5: Copying ZIP file to WordPress pod"

    # Copy ZIP file to WordPress pod
    POD_ZIP_PATH="${POD_TEMP_DIR}/${ASSET_NAME}"
    COPY_ZIP_OUTPUT=$(kubectl cp "$ASSET_NAME" "$NAMESPACE/$POD_NAME:$POD_ZIP_PATH" 2>&1)
    COPY_ZIP_EXIT_CODE=$?

    if [[ $COPY_ZIP_EXIT_CODE -eq 0 ]]; then
        echo -e "${GREEN}✓ ZIP file copied to WordPress pod${NC}"
        log_message "SUCCESS: ZIP file copied to WordPress pod"
    else
        echo -e "${RED}✗ Failed to copy ZIP file to WordPress pod${NC}"
        echo -e "${RED}Error output:${NC}"
        echo "$COPY_ZIP_OUTPUT"
        log_message "ERROR: Failed to copy ZIP file to WordPress pod"
        log_message "Copy ZIP error: $COPY_ZIP_OUTPUT"
        exit 1
    fi

    # Step 6: Extract plugin in WordPress pod
    echo -e "${CYAN}Step 6: Extracting plugin in WordPress pod...${NC}"
    log_message "Step 6: Extracting plugin in WordPress pod"

    # Create extraction directory in WordPress pod
    POD_EXTRACT_DIR="${POD_TEMP_DIR}/extracted"
    MKDIR_EXTRACT_OUTPUT=$(kubectl exec -n "$NAMESPACE" "$POD_NAME" -- mkdir -p "$POD_EXTRACT_DIR" 2>&1)
    MKDIR_EXTRACT_EXIT_CODE=$?

    if [[ $MKDIR_EXTRACT_EXIT_CODE -eq 0 ]]; then
        echo -e "${GREEN}✓ Extraction directory created in WordPress pod${NC}"
        log_message "SUCCESS: Extraction directory created in WordPress pod"
    else
        echo -e "${RED}✗ Failed to create extraction directory in WordPress pod${NC}"
        echo -e "${RED}Error output:${NC}"
        echo "$MKDIR_EXTRACT_OUTPUT"
        log_message "ERROR: Failed to create extraction directory in WordPress pod"
        log_message "Mkdir extract error: $MKDIR_EXTRACT_OUTPUT"
        exit 1
    fi

    # Clean the extraction directory first to avoid overwrite prompts
    kubectl exec -n "$NAMESPACE" "$POD_NAME" -- rm -rf "$POD_EXTRACT_DIR"/* 2>>"$LOG_FILE" || true

    # Extract the plugin in WordPress pod using copied unzip with overwrite flag
    EXTRACT_OUTPUT=$(kubectl exec -n "$NAMESPACE" "$POD_NAME" -- "$POD_UNZIP_PATH" -o -q "$POD_ZIP_PATH" -d "$POD_EXTRACT_DIR" 2>&1)
    EXTRACT_EXIT_CODE=$?

    if [[ $EXTRACT_EXIT_CODE -eq 0 ]]; then
        echo -e "${GREEN}✓ Plugin extracted in WordPress pod${NC}"
        log_message "SUCCESS: Plugin extracted in WordPress pod"
    else
        echo -e "${RED}✗ Failed to extract plugin in WordPress pod${NC}"
        echo -e "${RED}Error output:${NC}"
        echo "$EXTRACT_OUTPUT"
        log_message "ERROR: Failed to extract plugin in WordPress pod"
        log_message "Extract error: $EXTRACT_OUTPUT"
        exit 1
    fi

    # Step 7: Copy extracted plugin to WordPress plugins directory
    echo -e "${CYAN}Step 7: Copying extracted plugin to WordPress plugins directory...${NC}"
    log_message "Step 7: Copying extracted plugin to WordPress plugins directory"

    # Copy all extracted files to the pod's plugins directory
    COPY_PLUGIN_OUTPUT=$(kubectl exec -n "$NAMESPACE" "$POD_NAME" -- cp -r "$POD_EXTRACT_DIR"/. "$POD_PLUGINS_DIR"/ 2>&1)
    COPY_PLUGIN_EXIT_CODE=$?

    if [[ $COPY_PLUGIN_EXIT_CODE -eq 0 ]]; then
        echo -e "${GREEN}✓ Plugin files copied to plugins directory${NC}"
        log_message "SUCCESS: Plugin files copied to plugins directory"
    else
        echo -e "${RED}✗ Failed to copy plugin files to plugins directory${NC}"
        echo -e "${RED}Error output:${NC}"
        echo "$COPY_PLUGIN_OUTPUT"
        log_message "ERROR: Failed to copy plugin files to plugins directory"
        log_message "Copy plugin error: $COPY_PLUGIN_OUTPUT"
        exit 1
    fi

    # Step 8: Activate plugin using WP-CLI
    echo -e "${CYAN}Step 8: Activating S3 Offload Media plugin using WP-CLI...${NC}"
    log_message "Step 8: Activating S3 Offload Media plugin using WP-CLI"

    # First, check if WP-CLI is available in the pod
    WP_CLI_CHECK=$(kubectl exec -n "$NAMESPACE" "$POD_NAME" -- which wp 2>&1)
    WP_CLI_EXIT_CODE=$?

    if [[ $WP_CLI_EXIT_CODE -ne 0 ]]; then
        echo -e "${RED}✗ WP-CLI is not available in the WordPress pod${NC}"
        log_message "ERROR: WP-CLI is not available in the WordPress pod"
        exit 1
    fi

    echo -e "${GREEN}✓ WP-CLI found: $WP_CLI_CHECK${NC}"
    log_message "SUCCESS: WP-CLI found at: $WP_CLI_CHECK"

    # Get the plugin directory name from WordPress pod
    PLUGIN_DIR_NAME=$(kubectl exec -n "$NAMESPACE" "$POD_NAME" -- ls -1 "$POD_EXTRACT_DIR" 2>>"$LOG_FILE" | head -n 1)
    if [[ -z "$PLUGIN_DIR_NAME" ]]; then
        echo -e "${RED}✗ Could not determine plugin directory name${NC}"
        log_message "ERROR: Could not determine plugin directory name"
        exit 1
    fi

    echo -e "${CYAN}Plugin directory name: $PLUGIN_DIR_NAME${NC}"
    log_message "Plugin directory name: $PLUGIN_DIR_NAME"

    # Activate the plugin using WP-CLI
    ACTIVATE_OUTPUT=$(kubectl exec -n "$NAMESPACE" "$POD_NAME" -- wp plugin activate "$PLUGIN_DIR_NAME" --path=/bitnami/wordpress 2>&1)
    ACTIVATE_EXIT_CODE=$?

    if [[ $ACTIVATE_EXIT_CODE -eq 0 ]]; then
        echo -e "${GREEN}✓ Plugin activated successfully${NC}"
        log_message "SUCCESS: Plugin activated successfully"
    else
        echo -e "${RED}✗ Failed to activate plugin${NC}"
        echo -e "${RED}Error output:${NC}"
        echo "$ACTIVATE_OUTPUT"
        log_message "ERROR: Failed to activate plugin"
        log_message "Activation error: $ACTIVATE_OUTPUT"
        exit 1
    fi

    # Step 9: Set proper permissions in WordPress pod (if possible)
    echo -e "${CYAN}Step 9: Setting proper permissions in WordPress pod...${NC}"
    log_message "Step 9: Setting proper permissions in WordPress pod"

    # Try to set permissions, but don't fail if it doesn't work (user may not have permission)
    PERMISSIONS_OUTPUT=$(kubectl exec -n "$NAMESPACE" "$POD_NAME" -- sh -c "
        find '$POD_PLUGINS_DIR' -type d -exec chmod 755 {} \; 2>/dev/null &&
        find '$POD_PLUGINS_DIR' -type f -exec chmod 644 {} \; 2>/dev/null
    " 2>&1)
    PERMISSIONS_EXIT_CODE=$?

    if [[ $PERMISSIONS_EXIT_CODE -eq 0 ]]; then
        echo -e "${GREEN}✓ Permissions set successfully${NC}"
        log_message "SUCCESS: Permissions set successfully"
    else
        echo -e "${YELLOW}Warning: Could not set all permissions (plugin should still work)${NC}"
        log_message "WARNING: Could not set all permissions (this is normal for non-root users)"
        log_message "Permissions output: $PERMISSIONS_OUTPUT"
    fi

    # Step 10: Clean up temporary files
    echo -e "${CYAN}Step 10: Cleaning up temporary files...${NC}"
    log_message "Step 10: Cleaning up temporary files"

    # Clean up files in WordPress pod (including unzip binary, ZIP file, and extracted files)
    POD_CLEANUP_OUTPUT=$(kubectl exec -n "$NAMESPACE" "$POD_NAME" -- rm -rf "$POD_TEMP_DIR" 2>&1)
    POD_CLEANUP_EXIT_CODE=$?

    if [[ $POD_CLEANUP_EXIT_CODE -eq 0 ]]; then
        echo -e "${GREEN}✓ Cleaned up temporary files (including unzip binary) in WordPress pod${NC}"
        log_message "SUCCESS: Cleaned up temporary files (including unzip binary) in WordPress pod"
    else
        echo -e "${YELLOW}Warning: Failed to clean up temporary files in WordPress pod${NC}"
        log_message "WARNING: Failed to clean up temporary files in WordPress pod"
        log_message "Pod cleanup error: $POD_CLEANUP_OUTPUT"
    fi

    # Clean up files in job container
    LOCAL_CLEANUP_OUTPUT=$(rm -rf "$LOCAL_TEMP_DIR" 2>&1)
    LOCAL_CLEANUP_EXIT_CODE=$?

    if [[ $LOCAL_CLEANUP_EXIT_CODE -eq 0 ]]; then
        echo -e "${GREEN}✓ Cleaned up temporary files in job container${NC}"
        log_message "SUCCESS: Cleaned up temporary files in job container"
    else
        echo -e "${YELLOW}Warning: Failed to clean up temporary files in job container${NC}"
        log_message "WARNING: Failed to clean up temporary files in job container"
        log_message "Local cleanup error: $LOCAL_CLEANUP_OUTPUT"
    fi
}

install_must_use_plugins
install_s3_offload_media_plugin



echo ""
echo -e "${GREEN}✓ WordPress S3 Offload Media plugin installation completed successfully!${NC}"
echo -e "${GREEN}  Plugin installed to: $POD_PLUGINS_DIR${NC}"
echo -e "${GREEN}  Plugin activated and ready to use${NC}"
if [[ -n "${BASE64_PROTECT_PLUGINS_PHP_FILE_CONTENT:-}" ]]; then
    echo -e "${GREEN}  Must-Use Plugin installed to: $POD_MU_PLUGINS_DIR${NC}"
    echo -e "${GREEN}  protect-plugins.php is now active (automatically loaded)${NC}"
fi
echo -e "${GREEN}  Log file: $LOG_FILE${NC}"
echo -e "${GREEN}  The plugin is now active and will appear in the Plugins page.${NC}"
log_message "WordPress S3 Offload Media plugin installation completed successfully!"
log_message "Plugin installed to: $POD_PLUGINS_DIR"
if [[ -n "${BASE64_PROTECT_PLUGINS_PHP_FILE_CONTENT:-}" ]]; then
    log_message "Must-Use Plugin installed to: $POD_MU_PLUGINS_DIR"
fi
log_message "Plugin activated and ready to use"