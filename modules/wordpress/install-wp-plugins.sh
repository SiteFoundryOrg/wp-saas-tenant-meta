#!/bin/bash

# WordPress Plugin Installation Script
# This script connects to a WordPress pod in the specified namespace and installs plugins
# Designed for use in Kubernetes Jobs - reads configuration from environment variables

set -euo pipefail

# Color definitions
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color
# Read configuration from environment variables
NAMESPACE="${NAMESPACE:-}"
POD_NAME="${POD_NAME:-}"
PLUGIN_NAMES_STR="${PLUGIN_NAMES:-}"

# Check if namespace is provided
if [[ -z "$NAMESPACE" ]]; then
    echo -e "${RED}Error: NAMESPACE environment variable must be set${NC}"
    exit 1
fi

# Check if plugin names are provided
if [[ -z "$PLUGIN_NAMES_STR" ]]; then
    echo -e "${RED}Error: PLUGIN_NAMES environment variable must be set${NC}"
    exit 1
fi

# Parse plugin names (support both space-separated and comma-separated)
PLUGIN_NAMES=()
if [[ "$PLUGIN_NAMES_STR" == *","* ]]; then
    # Comma-separated
    IFS=',' read -ra PLUGIN_NAMES <<< "$PLUGIN_NAMES_STR"
else
    # Space-separated
    IFS=' ' read -ra PLUGIN_NAMES <<< "$PLUGIN_NAMES_STR"
fi

# Trim whitespace from each plugin name and filter out empty entries
FILTERED_PLUGINS=()
for plugin in "${PLUGIN_NAMES[@]}"; do
    trimmed=$(echo "$plugin" | xargs)
    if [[ -n "$trimmed" ]]; then
        FILTERED_PLUGINS+=("$trimmed")
    fi
done
PLUGIN_NAMES=("${FILTERED_PLUGINS[@]}")

# Check if we have at least one plugin
if [[ ${#PLUGIN_NAMES[@]} -eq 0 ]]; then
    echo -e "${RED}Error: At least one plugin name must be provided in PLUGIN_NAMES${NC}"
    exit 1
fi

# Check if kubectl is available
if ! command -v kubectl &> /dev/null; then
    echo -e "${RED}Error: kubectl is not installed or not in PATH${NC}"
    exit 1
fi

# Check if namespace exists
if ! kubectl get namespace "$NAMESPACE" &> /dev/null; then
    echo -e "${RED}Error: Namespace '$NAMESPACE' does not exist${NC}"
    exit 1
fi

# If pod is not specified, automatically find WordPress pod
if [[ -z "$POD_NAME" ]]; then
    echo -e "${BLUE}Searching for WordPress pods in namespace '$NAMESPACE'...${NC}"
    
    # Get WordPress pods (usually start with wordpress-)
    PODS=$(kubectl get pods -n "$NAMESPACE" -l app.kubernetes.io/name=wordpress -o jsonpath='{.items[*].metadata.name}' 2>/dev/null || echo "")
    
    # If not found, try other common label selectors
    if [[ -z "$PODS" ]]; then
        PODS=$(kubectl get pods -n "$NAMESPACE" -o jsonpath='{.items[?(@.metadata.name=~"wordpress.*")].metadata.name}' 2>/dev/null || echo "")
    fi
    
    # If still not found, list all pods
    if [[ -z "$PODS" ]]; then
        echo -e "${YELLOW}Warning: No WordPress-labeled pods found, listing all pods:${NC}"
        ALL_PODS=$(kubectl get pods -n "$NAMESPACE" -o jsonpath='{.items[*].metadata.name}' 2>/dev/null)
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
else
    echo -e "${GREEN}Using specified pod: $POD_NAME${NC}"
fi

# Check if pod exists
if ! kubectl get pod "$POD_NAME" -n "$NAMESPACE" &> /dev/null; then
    echo -e "${RED}Error: Pod '$POD_NAME' does not exist in namespace '$NAMESPACE'${NC}"
    exit 1
fi

# Check pod status
POD_STATUS=$(kubectl get pod "$POD_NAME" -n "$NAMESPACE" -o jsonpath='{.status.phase}' 2>/dev/null)
if [[ "$POD_STATUS" != "Running" ]]; then
    echo -e "${YELLOW}Warning: Pod status is '$POD_STATUS', commands may not execute properly${NC}"
fi

echo ""
echo -e "${BLUE}Preparing to install the following plugins:${NC}"
for plugin in "${PLUGIN_NAMES[@]}"; do
    echo -e "  - $plugin"
done
echo ""

# Install plugins
echo -e "${BLUE}Connecting to pod and installing plugins...${NC}"
echo ""

for plugin in "${PLUGIN_NAMES[@]}"; do
    echo -e "${BLUE}Installing plugin: $plugin${NC}"
    
    # Check if plugin is already installed
    if kubectl exec -n "$NAMESPACE" "$POD_NAME" -- wp plugin is-installed "$plugin" --allow-root 2>/dev/null; then
        # Plugin is installed, check if it's active
        if kubectl exec -n "$NAMESPACE" "$POD_NAME" -- wp plugin is-active "$plugin" --allow-root 2>/dev/null; then
            echo -e "${GREEN}✓ Plugin '$plugin' is already installed and activated${NC}"
        else
            # Plugin is installed but not active, activate it
            echo -e "${YELLOW}Plugin '$plugin' is installed but not active. Activating...${NC}"
            if kubectl exec -n "$NAMESPACE" "$POD_NAME" -- wp plugin activate "$plugin" --allow-root 2>/dev/null; then
                echo -e "${GREEN}✓ Successfully activated plugin: $plugin${NC}"
            else
                echo -e "${RED}✗ Failed to activate plugin: $plugin${NC}"
            fi
        fi
    else
        # Plugin is not installed, install and activate it
        # Use wp-cli to install and activate plugin
        # Bitnami WordPress images usually include wp-cli
        if kubectl exec -n "$NAMESPACE" "$POD_NAME" -- wp plugin install "$plugin" --activate --allow-root 2>/dev/null; then
            echo -e "${GREEN}✓ Successfully installed and activated plugin: $plugin${NC}"
        else
            echo -e "${RED}✗ Failed to install plugin: $plugin${NC}"
            echo -e "${YELLOW}Trying with --force option...${NC}"
            if kubectl exec -n "$NAMESPACE" "$POD_NAME" -- wp plugin install "$plugin" --activate --allow-root --force 2>/dev/null; then
                echo -e "${GREEN}✓ Successfully installed and activated plugin: $plugin (using --force)${NC}"
            else
                echo -e "${RED}✗ Unable to install plugin: $plugin${NC}"
            fi
        fi
    fi
    echo ""
done

echo -e "${GREEN}Done!${NC}"

