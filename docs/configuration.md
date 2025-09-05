# Configuration Reference

Complete reference for all configuration options in the Kanidm SSO stack.

## Environment Variables

### Core Configuration

#### STACK_NAME
- **Required**: Yes
- **Default**: None
- **Description**: Name of the stack used for Docker secrets path resolution
- **Example**: `kanidm`

#### KANIDM_DOMAIN
- **Required**: Yes
- **Default**: None
- **Description**: Domain name where Kanidm will be accessible
- **Example**: `auth.yourdomain.com`

#### KANIDM_ORIGIN
- **Required**: Yes
- **Default**: None
- **Description**: Full origin URL for Kanidm including protocol
- **Example**: `https://auth.yourdomain.com`

### Database Configuration

#### POSTGRES_HOST
- **Required**: No
- **Default**: `postgres`
- **Description**: PostgreSQL hostname (container name in Docker network)
- **Example**: `postgres`

#### POSTGRES_PORT
- **Required**: No
- **Default**: `5432`
- **Description**: PostgreSQL port number
- **Example**: `5432`

#### POSTGRES_DB
- **Required**: No
- **Default**: `kanidm`
- **Description**: PostgreSQL database name
- **Example**: `kanidm`

#### POSTGRES_USER
- **Required**: No
- **Default**: `kanidm`
- **Description**: PostgreSQL username
- **Example**: `kanidm`

### Security Configuration

#### LOG_LEVEL
- **Required**: No
- **Default**: `info`
- **Description**: Logging verbosity level
- **Valid Values**: `trace`, `debug`, `info`, `warn`, `error`
- **Example**: `info`

#### TRUST_X_FORWARD_FOR
- **Required**: No
- **Default**: `true`
- **Description**: Trust X-Forwarded-For headers from reverse proxy
- **Valid Values**: `true`, `false`
- **Example**: `true`

#### SESSION_TIMEOUT
- **Required**: No
- **Default**: `3600`
- **Description**: Session timeout in seconds
- **Example**: `3600` (1 hour)

#### PASSWORD_MIN_LENGTH
- **Required**: No
- **Default**: `8`
- **Description**: Minimum password length for users
- **Example**: `12`

### Backup Configuration

#### ONLINE_BACKUP_ENABLED
- **Required**: No
- **Default**: `false`
- **Description**: Enable Kanidm online backup functionality
- **Valid Values**: `true`, `false`
- **Example**: `false`

## Docker Compose Configuration

### Networks

#### default
- **Type**: Bridge network
- **Purpose**: Internal communication between services
- **Services**: PostgreSQL, Kanidm

#### npm_nw
- **Type**: External network
- **Purpose**: Connection to Nginx Proxy Manager
- **Services**: Kanidm only

### Volumes

#### postgres_data
- **Type**: Named volume
- **Purpose**: PostgreSQL data persistence
- **Mount Point**: `/var/lib/postgresql/data`

### Secrets

Secrets are read from host filesystem and mounted to containers:

#### postgres_password
- **Host Path**: `/opt/${STACK_NAME}/secrets/postgres_password`
- **Container Path**: `/run/secrets/postgres_password`
- **Used By**: PostgreSQL, Kanidm

#### admin_password
- **Host Path**: `/opt/${STACK_NAME}/secrets/admin_password`
- **Container Path**: `/run/secrets/admin_password`
- **Used By**: Kanidm

### Health Checks

#### PostgreSQL Health Check
```yaml
healthcheck:
  test: ["CMD-SHELL", "pg_isready -U ${POSTGRES_USER:-kanidm} -d ${POSTGRES_DB:-kanidm}"]
  interval: 10s
  timeout: 5s
  retries: 5
```

## Kanidm Server Configuration

The Kanidm server configuration is generated from a template with environment variable substitution.

### Template File Structure

```toml
# Server binding
bindaddress = "0.0.0.0:8443"
domain = "${KANIDM_DOMAIN}"
origin = "${KANIDM_ORIGIN}"

# Database connection
db_uri = "postgresql://${POSTGRES_USER}:${POSTGRES_PASSWORD}@${POSTGRES_HOST}:${POSTGRES_PORT}/${POSTGRES_DB}"

# Logging
log_level = "${LOG_LEVEL:-info}"

# Reverse proxy trust
[trust_x_forward_for]
enable = ${TRUST_X_FORWARD_FOR:-true}

# Online backups
[online_backup]
enabled = ${ONLINE_BACKUP_ENABLED:-false}

# Security settings
[security]
session_timeout = ${SESSION_TIMEOUT:-3600}

# Password policy
[password_policy]
minimum_length = ${PASSWORD_MIN_LENGTH:-8}

# Admin credentials
[admin_credentials]
admin_password = "${ADMIN_PASSWORD}"
```

### Configuration File Locations

#### Container Paths
- **Template**: `/kanidm-server.toml.template`
- **Generated Config**: `/data/config/server.toml`
- **Data Directory**: `/data`
- **Certificates**: `/data/certs`

#### Host Paths (when mounted)
- **Config Directory**: `./kanidm/config`
- **Data Directory**: `./kanidm/data`
- **Certificates**: `./kanidm/certs`

## Network Configuration

### Port Mappings

#### Kanidm
- **Container Port**: `8443`
- **Host Port**: `8443`
- **Protocol**: HTTP (TLS termination at reverse proxy)
- **Access**: Through reverse proxy only

#### PostgreSQL
- **Container Port**: `5432`
- **Host Port**: Not exposed
- **Protocol**: PostgreSQL
- **Access**: Internal network only

### Reverse Proxy Headers

Required headers for proper Kanidm operation:

```nginx
proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
proxy_set_header X-Forwarded-Proto $scheme;
proxy_set_header X-Real-IP $remote_addr;
proxy_set_header Host $host;
```

## Security Configuration Details

### File Permissions

#### Secrets Directory
```bash
/opt/kanidm/secrets/
├── postgres_password (600, root:root)
└── admin_password (600, root:root)
```

#### Configuration Files
```bash
/opt/kanidm/
├── entrypoint.sh (755, root:root)
└── kanidm-server.toml.template (644, root:root)
```

### Container Security

#### Security Options
- **Non-privileged**: Containers run as non-root users where possible
- **Read-only filesystem**: Application containers use read-only root filesystem
- **No new privileges**: Prevents privilege escalation

#### Resource Limits
```yaml
# Recommended resource limits
deploy:
  resources:
    limits:
      memory: 512M
      cpus: '0.5'
    reservations:
      memory: 256M
      cpus: '0.25'
```

## Development vs Production Configuration

### Development (SQLite)

```yaml
# Use docker-compose-sqlite.yml for development
services:
  kanidm:
    image: kanidm/server:latest
    volumes:
      - ./kanidm/db:/data/db  # SQLite database
    environment:
      - KANIDM_CONFIG_FILE=/data/config/server.toml
```

### Production (PostgreSQL)

```yaml
# Use docker-compose.yml for production
services:
  postgres:
    image: postgres:15-alpine
    # Dedicated PostgreSQL service
  
  kanidm:
    image: kanidm/server:latest
    depends_on:
      postgres:
        condition: service_healthy
```

## Monitoring Configuration

### Log Levels

#### trace
- **Use Case**: Debugging complex issues
- **Output**: Extremely verbose, all function calls
- **Performance Impact**: High

#### debug
- **Use Case**: Development and troubleshooting
- **Output**: Detailed operational information
- **Performance Impact**: Medium

#### info
- **Use Case**: Production monitoring
- **Output**: Important events and status
- **Performance Impact**: Low

#### warn
- **Use Case**: Production with minimal logging
- **Output**: Warning conditions only
- **Performance Impact**: Very low

#### error
- **Use Case**: Production error tracking only
- **Output**: Error conditions only
- **Performance Impact**: Minimal

### Health Check Endpoints

Kanidm provides built-in health endpoints:

- **Status**: `https://auth.yourdomain.com/status`
- **Health**: `https://auth.yourdomain.com/health`

## Backup Configuration

### PostgreSQL Backup

#### Automated Backup Script
```bash
#!/bin/bash
# Daily backup cron job
BACKUP_DIR="/opt/kanidm/backups"
DATE=$(date +%Y%m%d_%H%M%S)

docker exec kanidm-postgres pg_dump -U kanidm kanidm | gzip > "$BACKUP_DIR/kanidm_$DATE.sql.gz"

# Cleanup old backups (keep 7 days)
find "$BACKUP_DIR" -name "kanidm_*.sql.gz" -mtime +7 -delete
```

#### Backup Verification
```bash
# Test backup integrity
gunzip -t /opt/kanidm/backups/kanidm_YYYYMMDD_HHMMSS.sql.gz
```

### Configuration Backup

```bash
# Backup configuration and secrets
tar -czf kanidm_config_backup.tar.gz \
  /opt/kanidm/secrets/ \
  /opt/kanidm/*.toml \
  /opt/kanidm/entrypoint.sh
```

## Performance Tuning

### PostgreSQL Optimization

```yaml
# PostgreSQL performance settings
environment:
  - POSTGRES_SHARED_PRELOAD_LIBRARIES=pg_stat_statements
  - POSTGRES_MAX_CONNECTIONS=100
  - POSTGRES_SHARED_BUFFERS=256MB
  - POSTGRES_EFFECTIVE_CACHE_SIZE=1GB
```

### Container Resource Limits

```yaml
# Production resource limits
deploy:
  resources:
    limits:
      memory: 1G
      cpus: '1.0'
    reservations:
      memory: 512M
      cpus: '0.5'
```

## Troubleshooting Configuration

### Common Configuration Issues

#### Environment Variable Not Applied
```bash
# Check container environment
docker exec kanidm env | grep KANIDM

# Verify template processing
docker exec kanidm cat /data/config/server.toml
```

#### Database Connection Issues
```bash
# Test database connectivity
docker exec kanidm-postgres pg_isready -U kanidm -d kanidm

# Check database URI in config
docker exec kanidm grep db_uri /data/config/server.toml
```

#### Secret Access Issues
```bash
# Verify secret files
ls -la /opt/kanidm/secrets/

# Check secret mount in container
docker exec kanidm ls -la /run/secrets/
```

### Configuration Validation

```bash
# Validate TOML syntax
docker exec kanidm /sbin/kanidmd configtest -c /data/config/server.toml

# Check configuration completeness
docker exec kanidm /sbin/kanidmd doctor -c /data/config/server.toml
```
