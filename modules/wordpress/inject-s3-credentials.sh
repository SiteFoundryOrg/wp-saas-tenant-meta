#!/bin/bash

# WordPress S3 Credentials Injection Script
# This script connects to a WordPress pod in the specified namespace and initializes
# WP Offload Media Lite plugin with AWS S3 credentials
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
POD_NAME="${POD_NAME:-}"
AWS_ACCESS_KEY_ID="${AWS_ACCESS_KEY_ID:-}"
AWS_SECRET_ACCESS_KEY="${AWS_SECRET_ACCESS_KEY:-}"
AWS_BUCKET="${AWS_BUCKET:-}"
AWS_DEFAULT_REGION="${AWS_DEFAULT_REGION:-}"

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

# Check if namespace exists
if ! kubectl get namespace "$NAMESPACE" &> /dev/null; then
    echo -e "${RED}Error: Namespace '$NAMESPACE' does not exist${NC}"
    exit 1
fi

# If pod is not specified, automatically find WordPress pod
if [[ -z "$POD_NAME" ]]; then
    echo -e "${CYAN}Searching for WordPress pods in namespace '$NAMESPACE'...${NC}"
    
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
echo -e "${CYAN}Configuration Summary:${NC}"
echo -e "  Provider: AWS S3"
echo -e "  Bucket: $AWS_BUCKET"
echo -e "  Region: $AWS_DEFAULT_REGION"
echo -e "  Access Key ID: ${AWS_ACCESS_KEY_ID:0:8}****"
echo ""

# Check if WP Offload Media Lite plugin is installed
echo -e "${CYAN}Checking if WP Offload Media Lite plugin is installed...${NC}"
if ! kubectl exec -n "$NAMESPACE" "$POD_NAME" -- wp plugin is-installed amazon-s3-and-cloudfront --allow-root 2>/dev/null; then
    echo -e "${YELLOW}Warning: WP Offload Media Lite plugin (amazon-s3-and-cloudfront) is not installed${NC}"
    echo -e "${YELLOW}Attempting to install the plugin first...${NC}"
    
    if kubectl exec -n "$NAMESPACE" "$POD_NAME" -- wp plugin install amazon-s3-and-cloudfront --activate --allow-root 2>/dev/null; then
        echo -e "${GREEN}✓ Successfully installed and activated WP Offload Media Lite${NC}"
    else
        echo -e "${RED}✗ Failed to install WP Offload Media Lite plugin${NC}"
        echo -e "${RED}Please install the plugin manually before running this script${NC}"
        exit 1
    fi
else
    # Check if plugin is active
    if ! kubectl exec -n "$NAMESPACE" "$POD_NAME" -- wp plugin is-active amazon-s3-and-cloudfront --allow-root 2>/dev/null; then
        echo -e "${YELLOW}Plugin is installed but not active. Activating...${NC}"
        if kubectl exec -n "$NAMESPACE" "$POD_NAME" -- wp plugin activate amazon-s3-and-cloudfront --allow-root 2>/dev/null; then
            echo -e "${GREEN}✓ Successfully activated WP Offload Media Lite${NC}"
        else
            echo -e "${RED}✗ Failed to activate WP Offload Media Lite plugin${NC}"
            exit 1
        fi
    else
        echo -e "${GREEN}✓ WP Offload Media Lite plugin is installed and active${NC}"
    fi
fi

echo ""
echo -e "${CYAN}Initializing WP Offload Media Lite with AWS S3 credentials...${NC}"
echo ""

# Try to get more verbose output
JSON=$(jq -n \
  --arg provider "aws" \
  --arg key "$AWS_ACCESS_KEY_ID" \
  --arg secret "$AWS_SECRET_ACCESS_KEY" \
  --arg bucket "$AWS_BUCKET" \
  --arg region "$AWS_DEFAULT_REGION" \
  '{provider:$provider,"access-key-id":$key,"secret-access-key":$secret,"bucket":$bucket,"region":$region,"copy-to-s3":true,"enable-object-prefix":true,"use-bucket-acls":false}')

# Capture both stdout and stderr
EXEC_OUTPUT=$(kubectl exec -n "$NAMESPACE" "$POD_NAME" -- wp option update as3cf_settings "$JSON" --allow-root 2>&1)
EXEC_EXIT_CODE=$?

if [[ $EXEC_EXIT_CODE -eq 0 ]]; then
    echo -e "${GREEN}✓ Successfully initialized WP Offload Media Lite with AWS S3 credentials${NC}"
    # Show output if any
    if [[ -n "$EXEC_OUTPUT" ]]; then
        echo "$EXEC_OUTPUT"
    fi
else
    echo -e "${RED}✗ Failed to initialize WP Offload Media Lite with AWS S3 credentials${NC}"
    echo -e "${RED}Error output:${NC}"
    echo "$EXEC_OUTPUT"
    exit 1
fi
echo -e "${GREEN}Done!${NC}"
