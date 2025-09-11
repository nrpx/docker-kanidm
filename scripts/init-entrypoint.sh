#!/bin/bash
set -e

# Function to safely read Docker secrets
read_secret() {
    local secret_name="$1"
    local env_var="$2"
    
    if [ -f "/run/secrets/${secret_name}" ]; then
        local secret_value
        secret_value=$(cat "/run/secrets/${secret_name}")
        export "${env_var}=${secret_value}"
        echo "✓ Secret ${secret_name} loaded into variable ${env_var}"
    else
        echo "⚠ Warning: secret ${secret_name} not found, using environment variable ${env_var}"
    fi
}

# Function to substitute environment variables in configuration
substitute_env_vars() {
    echo "🔧 Preparing Kanidm configuration..."
    
    # Read secrets
    read_secret "postgres_password" "POSTGRES_PASSWORD"
    read_secret "admin_password" "ADMIN_PASSWORD"
    
    # Create configuration directory if it doesn't exist
    mkdir -p /tmp/config
    
    # Check for template file
    if [ ! -f "/scripts/kanidm-server.toml.template" ]; then
        echo "❌ Error: template file /scripts/kanidm-server.toml.template not found"
        exit 1
    fi
    
    # Install envsubst if not available
    if ! command -v envsubst &> /dev/null; then
        apk add --no-cache gettext
    fi
    
    # Substitute variables in template and create final configuration file
    envsubst < /scripts/kanidm-server.toml.template > /tmp/config/server.toml
    
    # Copy to final location
    cp /tmp/config/server.toml /data/config/server.toml
    
    # Save admin password for later use (not in main config)
    if [ -n "$ADMIN_PASSWORD" ]; then
        echo "$ADMIN_PASSWORD" > /data/config/admin_password
        chmod 600 /data/config/admin_password
        echo "✓ Admin password saved for initial setup"
    fi
    
    echo "✓ Configuration created: /data/config/server.toml"
    
    # Display main settings (without passwords)
    echo "📋 Main settings:"
    echo "  - Domain: ${KANIDM_DOMAIN:-not set}"
    echo "  - Origin: ${KANIDM_ORIGIN:-not set}"
    echo "  - PostgreSQL Host: ${POSTGRES_HOST:-postgres}"
    echo "  - PostgreSQL Database: ${POSTGRES_DB:-kanidm}"
    echo "  - Log Level: ${LOG_LEVEL:-info}"
    echo "  - Trust X-Forward-For: ${TRUST_X_FORWARD_FOR:-true}"
}

# Initialization function
init_kanidm() {
    echo "🚀 Initializing Kanidm configuration..."
    
    # Check required variables
    if [ -z "$KANIDM_DOMAIN" ]; then
        echo "❌ Error: KANIDM_DOMAIN variable is required"
        exit 1
    fi
    
    if [ -z "$KANIDM_ORIGIN" ]; then
        echo "❌ Error: KANIDM_ORIGIN variable is required"
        exit 1
    fi
    
    # Install postgresql-client for pg_isready
    apk add --no-cache postgresql-client
    
    # Wait for PostgreSQL to be ready
    echo "⏳ Waiting for PostgreSQL to be ready..."
    while ! pg_isready -h "${POSTGRES_HOST:-postgres}" -p "${POSTGRES_PORT:-5432}" -U "${POSTGRES_USER:-kanidm}" -d "${POSTGRES_DB:-kanidm}" 2>/dev/null; do
        sleep 2
        echo "  Still waiting for PostgreSQL..."
    done
    echo "✓ PostgreSQL is ready"
    
    substitute_env_vars
}

# Main logic
echo "🎯 Starting Kanidm init script"

# Initialize
init_kanidm

echo "✅ Kanidm configuration initialized successfully"
