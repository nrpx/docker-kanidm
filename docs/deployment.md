# Deployment Guide

Complete deployment guide for Kanidm SSO stack with production-ready configurations.

## Secure Password Generation

Before deploying, generate cryptographically secure passwords using one of these methods:

### Method 1: OpenSSL (Recommended)

```bash
# Generate 25-character password with letters and numbers
openssl rand -base64 32 | tr -d "=+/" | cut -c1-25
```

### Method 2: /dev/urandom

```bash
# Generate 24-character password with special characters
tr -dc 'A-Za-z0-9!@#$%^&*' < /dev/urandom | head -c 24
```

### Method 3: pwgen (requires installation)

```bash
# Install pwgen
sudo apt install pwgen

# Generate secure 24-character password
pwgen -s 24 1
```

## Secrets Preparation

Create and secure the secrets directory structure:

```bash
# Create secrets directory (replace 'kanidm' with your stack name)
sudo mkdir -p /opt/kanidm/secrets

# Generate secure random passwords
POSTGRES_PASSWORD=$(openssl rand -base64 32 | tr -d "=+/" | cut -c1-25)
ADMIN_PASSWORD=$(openssl rand -base64 32 | tr -d "=+/" | cut -c1-25)

# Alternative password generation methods:
# POSTGRES_PASSWORD=$(tr -dc 'A-Za-z0-9!@#$%^&*' < /dev/urandom | head -c 24)
# ADMIN_PASSWORD=$(pwgen -s 24 1)  # requires: sudo apt install pwgen

# Create secret files with generated passwords
echo "$POSTGRES_PASSWORD" | sudo tee /opt/kanidm/secrets/postgres_password
echo "$ADMIN_PASSWORD" | sudo tee /opt/kanidm/secrets/admin_password

# IMPORTANT: Save passwords securely!
echo "PostgreSQL password: $POSTGRES_PASSWORD"
echo "Admin password: $ADMIN_PASSWORD"

# Set proper file permissions
sudo chmod 600 /opt/kanidm/secrets/*
sudo chown root:root /opt/kanidm/secrets/*
```

## Environment Variables for Portainer Stack

When creating the stack in Portainer, use the following environment variables:

### Required Variables

| Variable | Description | Example Value |
|----------|-------------|---------------|
| `STACK_NAME` | Stack name (for secret paths) | `kanidm` |
| `KANIDM_DOMAIN` | Domain for Kanidm | `auth.yourdomain.com` |
| `KANIDM_ORIGIN` | Origin URL for Kanidm | `https://auth.yourdomain.com` |

### Optional Variables (with defaults)

| Variable | Description | Default Value |
|----------|-------------|---------------|
| `POSTGRES_DB` | PostgreSQL database name | `kanidm` |
| `POSTGRES_USER` | PostgreSQL username | `kanidm` |
| `POSTGRES_PORT` | PostgreSQL port | `5432` |
| `LOG_LEVEL` | Logging level | `info` |
| `TRUST_X_FORWARD_FOR` | Trust reverse proxy headers | `true` |
| `ONLINE_BACKUP_ENABLED` | Enable online backups | `false` |
| `SESSION_TIMEOUT` | Session timeout (seconds) | `3600` |
| `PASSWORD_MIN_LENGTH` | Minimum password length | `8` |

## Network Architecture

The stack uses two networks for enhanced security:

- **`default`** - Internal network for service communication (PostgreSQL ↔ Kanidm)
- **`npm_nw`** - External network for Nginx Proxy Manager access (Kanidm only)

This ensures PostgreSQL is not accessible externally while enabling proper reverse proxy integration.

## Step-by-Step Deployment

### 1. Directory Preparation

```bash
# Create directory structure on host server
sudo mkdir -p /opt/kanidm/{secrets,config,certs,data}

# Copy configuration files
sudo cp scripts/entrypoint.sh /opt/kanidm/
sudo cp config/kanidm-server.toml.template /opt/kanidm/
sudo chmod +x /opt/kanidm/entrypoint.sh
```

### 2. Portainer Stack Creation

1. Navigate to **Stacks** → **Add stack**
2. Set stack name: `kanidm`
3. Paste contents from `docker-compose.yml`
4. Add environment variables from the section above
5. Deploy the stack

Example environment variables for Portainer:

```env
STACK_NAME=kanidm
KANIDM_DOMAIN=auth.yourdomain.com
KANIDM_ORIGIN=https://auth.yourdomain.com
POSTGRES_DB=kanidm
POSTGRES_USER=kanidm
POSTGRES_PORT=5432
LOG_LEVEL=info
TRUST_X_FORWARD_FOR=true
ONLINE_BACKUP_ENABLED=false
SESSION_TIMEOUT=3600
PASSWORD_MIN_LENGTH=8
```

### 3. Nginx Proxy Manager Configuration

After stack deployment, configure NPM:

1. **Host**: `auth.yourdomain.com`
2. **Scheme**: `http`
3. **Forward Hostname/IP**: `kanidm`
4. **Forward Port**: `8443`
5. **SSL Certificate**: Your SSL certificate
6. **Advanced Configuration**:

```nginx
proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
proxy_set_header X-Forwarded-Proto $scheme;
proxy_set_header X-Real-IP $remote_addr;
proxy_set_header Host $host;
```

## Verification and Testing

### 1. Check Container Logs

```bash
# Check container logs
docker logs kanidm-postgres
docker logs kanidm
```

### 2. Verify Accessibility

1. Open browser and navigate to `https://auth.yourdomain.com`
2. Kanidm login page should appear
3. Login with admin credentials

### 3. Initial Configuration

After first login:

1. Create groups for your services
2. Create users
3. Configure OAuth2/OIDC clients for service integration

## Service Integration Examples

### Nextcloud

Add OIDC provider in Nextcloud settings:

```php
'oidc_login_provider_url' => 'https://auth.yourdomain.com',
'oidc_login_client_id' => 'nextcloud',
'oidc_login_client_secret' => 'your_client_secret',
```

### Vaultwarden

Configure Vaultwarden for SSO:

```env
SSO_ENABLED=true
SSO_AUTHORITY=https://auth.yourdomain.com
SSO_CLIENT_ID=vaultwarden
SSO_CLIENT_SECRET=your_client_secret
```

### Portainer

Configure OAuth in Portainer authentication settings:

- **Authorization URL**: `https://auth.yourdomain.com/ui/oauth2/authorise`
- **Access Token URL**: `https://auth.yourdomain.com/oauth2/token`
- **Resource URL**: `https://auth.yourdomain.com/oauth2/openid_userinfo`

## Backup and Recovery

### Automatic PostgreSQL Backups

Add cron task for regular backups:

```bash
# Add to crontab
0 2 * * * docker exec kanidm-postgres pg_dump -U kanidm kanidm > /opt/kanidm/backups/kanidm_$(date +\%Y\%m\%d).sql
```

### Manual Backup

```bash
# Create backup
docker exec kanidm-postgres pg_dump -U kanidm kanidm > kanidm_backup.sql

# Restore from backup
docker exec -i kanidm-postgres psql -U kanidm -d kanidm < kanidm_backup.sql
```

## Troubleshooting

### Database Issues

```bash
# Check PostgreSQL status
docker exec kanidm-postgres pg_isready -U kanidm -d kanidm

# Connect to database
docker exec -it kanidm-postgres psql -U kanidm -d kanidm
```

### Configuration Issues

```bash
# Check generated configuration
docker exec kanidm cat /data/config/server.toml

# Restart only Kanidm
docker restart kanidm
```

### Secrets Issues

```bash
# Check secret files exist
ls -la /opt/kanidm/secrets/

# Check secrets in container
docker exec kanidm ls -la /run/secrets/
```

## Updates and Maintenance

### Updating Kanidm

```bash
# Stop stack
docker-compose down

# Update images
docker pull kanidm/server:latest
docker pull postgres:15-alpine

# Start stack
docker-compose up -d
```

### Configuration Updates

1. Modify environment variables in Portainer
2. Restart the stack
3. Configuration will be automatically regenerated

## Production Hardening

See [Security Guidelines](security.md) for comprehensive security recommendations including:

- Password policy configuration
- Network access restrictions
- Monitoring and alerting
- Regular security audits
- Backup encryption
- Certificate management
