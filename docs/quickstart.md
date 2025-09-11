# Quick Start Guide

Get Kanidm SSO up and running in minutes with this streamlined guide.

## Prerequisites

- Docker and Docker Compose installed
- Nginx Proxy Manager (or similar reverse proxy)
- Domain name pointing to your server

## Architecture Overview

This setup uses an innovative init-container approach to handle Kanidm's scratch-based Docker image:

1. **kanidm-init** (Alpine) - Prepares configuration and waits for database
2. **kanidm** (Scratch) - Runs the actual Kanidm server with pre-generated config
3. **postgres** (Alpine) - PostgreSQL database with health checks

## Step 1: Prepare Host System

```bash
# Create directory structure
sudo mkdir -p /opt/kanidm/{secrets,config,certs,db,scripts}

# Generate secure passwords
POSTGRES_PASSWORD=$(openssl rand -base64 32 | tr -d "=+/" | cut -c1-25)
ADMIN_PASSWORD=$(openssl rand -base64 32 | tr -d "=+/" | cut -c1-25)

# Create secret files
echo "$POSTGRES_PASSWORD" | sudo tee /opt/kanidm/secrets/postgres_password
echo "$ADMIN_PASSWORD" | sudo tee /opt/kanidm/secrets/admin_password

# IMPORTANT: Save these passwords securely!
echo "PostgreSQL: $POSTGRES_PASSWORD"
echo "Admin: $ADMIN_PASSWORD"

# Set proper permissions
sudo chmod 600 /opt/kanidm/secrets/*

# Copy configuration files
sudo cp scripts/entrypoint.sh /opt/kanidm/scripts/
sudo cp config/kanidm-server.toml.template /opt/kanidm/scripts/
sudo chmod +x /opt/kanidm/scripts/entrypoint.sh
```

## Step 2: Deploy with Portainer

### Create New Stack

1. Navigate to **Stacks** → **Add stack**
2. Name: `kanidm`
3. Copy contents from `docker-compose.yml`

### Environment Variables

Set these required variables:

```env
KANIDM_DOMAIN=auth.yourdomain.com
KANIDM_ORIGIN=https://auth.yourdomain.com
```

Optional variables (with defaults):

```env
POSTGRES_DB=kanidm
POSTGRES_USER=kanidm
POSTGRES_PORT=5432
LOG_LEVEL=info
TRUST_X_FORWARD_FOR=true
ONLINE_BACKUP_ENABLED=false
SESSION_TIMEOUT=3600
PASSWORD_MIN_LENGTH=8
```

### Deploy

Click **Deploy the stack** and wait for containers to start.

## Step 3: Configure Reverse Proxy

### Nginx Proxy Manager

1. **Add Proxy Host**:
   - Domain Names: `auth.yourdomain.com`
   - Scheme: `http`
   - Forward Hostname/IP: `kanidm`
   - Forward Port: `8443`

2. **SSL**:
   - SSL Certificate: Your domain certificate
   - Force SSL: ✓
   - HTTP/2 Support: ✓

3. **Advanced** (Custom Nginx Configuration):
   ```nginx
   proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
   proxy_set_header X-Forwarded-Proto $scheme;
   proxy_set_header X-Real-IP $remote_addr;
   proxy_set_header Host $host;
   ```

## Step 4: Initial Setup

1. **Access Kanidm**: Open `https://auth.yourdomain.com`
2. **Login**: Use admin credentials from Step 1
3. **Create Users**: Add users and groups as needed
4. **Setup OAuth Clients**: Configure clients for service integration

## Step 5: Verify Deployment

### Check Container Status

```bash
docker ps | grep kanidm
docker logs kanidm
docker logs kanidm-postgres
```

### Test Database Connection

```bash
docker exec kanidm-postgres pg_isready -U kanidm -d kanidm
```

### Verify Configuration

```bash
docker exec kanidm cat /data/config/server.toml
```

## What's Next?

- 📖 Read the [Integration Guide](integration.md) to connect your services
- 🔒 Review [Security Guidelines](security.md) for production hardening
- ⚙️ Check [Configuration Reference](configuration.md) for advanced options

## Troubleshooting

### Common Issues

**Container won't start:**
```bash
# Check logs
docker logs kanidm
docker logs kanidm-postgres

# Verify secrets
ls -la /opt/kanidm/secrets/
```

**Can't connect to database:**
```bash
# Check PostgreSQL status
docker exec kanidm-postgres pg_isready -U kanidm -d kanidm

# Restart services
docker restart kanidm-postgres
docker restart kanidm
```

**Configuration issues:**
```bash
# Check generated config
docker exec kanidm cat /data/config/server.toml

# Verify environment variables
docker exec kanidm env | grep KANIDM
```

For detailed troubleshooting, see the [Deployment Guide](deployment.md).
