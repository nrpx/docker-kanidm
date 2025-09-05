# Security Guidelines for Kanidm

Comprehensive security recommendations for production Kanidm deployments.

## Password Security

### Password Requirements

- **Minimum length**: 20+ characters
- **Complexity**: Combination of letters, numbers, and special characters
- **Uniqueness**: Each password must be unique
- **No dictionary words**: Only random generation

### Recommended Generation Methods

#### 1. OpenSSL (Pre-installed)

```bash
# Basic password (letters + numbers)
openssl rand -base64 32 | tr -d "=+/" | cut -c1-25

# For critical systems (longer)
openssl rand -base64 48 | tr -d "=+/" | cut -c1-32
```

**Advantages:**
- Available on all systems with OpenSSL
- High entropy quality
- Easy to automate

#### 2. /dev/urandom + tr

```bash
# With basic special characters
tr -dc 'A-Za-z0-9!@#$%^&*' < /dev/urandom | head -c 24

# Letters and numbers only (compatibility)
tr -dc 'A-Za-z0-9' < /dev/urandom | head -c 28

# Extended character set
tr -dc 'A-Za-z0-9!@#$%^&*()_+-=[]{}|;:,.<>?' < /dev/urandom | head -c 20
```

**Advantages:**
- Full control over character set
- High entropy from /dev/urandom
- No additional packages required

#### 3. pwgen (Requires installation)

```bash
# Installation
sudo apt install pwgen

# Secure password without ambiguous characters
pwgen -s 24 1

# Password with capitals and numbers
pwgen -c -n 20 1

# Password with special characters
pwgen -s -y 18 1
```

**Advantages:**
- Specialized tool
- Multiple configuration options
- Excludes similar characters (0/O, 1/l)

### Bulk Password Generation Script

```bash
#!/bin/bash
# generate_passwords.sh

generate_password() {
    local name="$1"
    local length="${2:-24}"
    local password=$(openssl rand -base64 $((length * 2)) | tr -d "=+/" | cut -c1-$length)
    echo "$name: $password"
    return 0
}

echo "=== Kanidm SSO Passwords ==="
generate_password "PostgreSQL" 28
generate_password "Kanidm Admin" 24
generate_password "OAuth Client Secret" 32
echo "============================"
echo "SAVE THESE PASSWORDS SECURELY!"
```

## Secrets Management

### File System Storage

```bash
# Create structure with proper permissions
sudo mkdir -p /opt/kanidm/secrets
sudo chmod 700 /opt/kanidm/secrets

# Create secret files
echo "$PASSWORD" | sudo tee /opt/kanidm/secrets/secret_name
sudo chmod 600 /opt/kanidm/secrets/*
sudo chown root:root /opt/kanidm/secrets/*

# Verify permissions
ls -la /opt/kanidm/secrets/
```

### Automated Password Rotation

```bash
#!/bin/bash
# rotate_passwords.sh

STACK_NAME="kanidm"
BACKUP_DIR="/opt/$STACK_NAME/backups/passwords"

# Backup current passwords
mkdir -p "$BACKUP_DIR"
sudo cp -r "/opt/$STACK_NAME/secrets" "$BACKUP_DIR/$(date +%Y%m%d_%H%M%S)"

# Generate new passwords
NEW_POSTGRES_PASSWORD=$(openssl rand -base64 32 | tr -d "=+/" | cut -c1-28)
NEW_ADMIN_PASSWORD=$(openssl rand -base64 32 | tr -d "=+/" | cut -c1-24)

# Update secret files
echo "$NEW_POSTGRES_PASSWORD" | sudo tee "/opt/$STACK_NAME/secrets/postgres_password"
echo "$NEW_ADMIN_PASSWORD" | sudo tee "/opt/$STACK_NAME/secrets/admin_password"

echo "Passwords updated. Restart stack to apply changes."
echo "PostgreSQL: $NEW_POSTGRES_PASSWORD"
echo "Admin: $NEW_ADMIN_PASSWORD"
```

## Kanidm Security Configuration

### Password Policies

Set in environment variables:

```env
PASSWORD_MIN_LENGTH=12
SESSION_TIMEOUT=1800  # 30 minutes for critical systems
```

### Access Restrictions

```bash
# IP restrictions in NPM
# Add to Custom locations:
location / {
    allow 192.168.1.0/24;    # Local network
    allow 10.0.0.0/8;        # VPN
    deny all;
    
    proxy_pass http://kanidm:8443;
}
```

### Security Monitoring

```bash
# Check login attempts
docker logs kanidm | grep -i "failed\|error\|unauthorized"

# Monitor database connections
docker exec kanidm-postgres psql -U kanidm -d kanidm -c "
SELECT datname, usename, client_addr, state 
FROM pg_stat_activity 
WHERE datname = 'kanidm';
"
```

## Backup and Recovery Security

### Encrypted Backups

```bash
#!/bin/bash
# backup_secrets.sh

STACK_NAME="kanidm"
BACKUP_DIR="/opt/backups/secrets"
DATE=$(date +%Y%m%d_%H%M%S)

mkdir -p "$BACKUP_DIR"

# Create archive of secrets
sudo tar -czf "/tmp/secrets_$DATE.tar.gz" -C "/opt/$STACK_NAME" secrets/

# Encrypt archive (requires password)
gpg --symmetric --cipher-algo AES256 "/tmp/secrets_$DATE.tar.gz"

# Move to secure location
sudo mv "/tmp/secrets_$DATE.tar.gz.gpg" "$BACKUP_DIR/"
sudo rm "/tmp/secrets_$DATE.tar.gz"

echo "Encrypted backup created: $BACKUP_DIR/secrets_$DATE.tar.gz.gpg"
```

### Backup Recovery

```bash
# Decrypt
gpg --decrypt secrets_YYYYMMDD_HHMMSS.tar.gz.gpg > secrets_backup.tar.gz

# Restore
sudo tar -xzf secrets_backup.tar.gz -C /opt/kanidm/
sudo chmod 600 /opt/kanidm/secrets/*
sudo chown root:root /opt/kanidm/secrets/*
```

## Security Audit Checklist

### Essential Security Measures

- [ ] Unique random passwords for all services
- [ ] File permissions 600 for secret files
- [ ] Owner root:root for secrets directory
- [ ] Regular password updates (every 6 months)
- [ ] Encrypted secret backups
- [ ] Log monitoring for suspicious activity
- [ ] IP access restrictions in NPM
- [ ] Short session timeouts configured
- [ ] Unnecessary services and ports disabled

### Verification Commands

```bash
# Check file permissions
find /opt/kanidm/secrets -type f -exec ls -la {} \;

# Check password length (root only)
sudo cat /opt/kanidm/secrets/postgres_password | wc -c  # should be >20

# Check running processes
ps aux | grep kanidm

# Check network connections
netstat -tlnp | grep :8443
```

## Network Security

### Firewall Configuration

```bash
# Allow only necessary ports
sudo ufw allow 22/tcp    # SSH
sudo ufw allow 80/tcp    # HTTP (NPM)
sudo ufw allow 443/tcp   # HTTPS (NPM)
sudo ufw deny 8443/tcp   # Block direct Kanidm access
sudo ufw deny 5432/tcp   # Block direct PostgreSQL access
sudo ufw enable
```

### Docker Network Isolation

The stack uses separate networks:
- `default` - Internal communication only
- `npm_nw` - External access through reverse proxy only

### TLS/SSL Configuration

```nginx
# NPM SSL configuration
ssl_protocols TLSv1.2 TLSv1.3;
ssl_ciphers ECDHE-RSA-AES128-GCM-SHA256:ECDHE-RSA-AES256-GCM-SHA384;
ssl_prefer_server_ciphers off;
add_header Strict-Transport-Security "max-age=63072000" always;
```

## Monitoring and Alerting

### Log Monitoring

```bash
#!/bin/bash
# monitor_security.sh

LOG_FILE="/var/log/kanidm_security.log"

# Monitor failed login attempts
docker logs kanidm --since 1h | grep -i "authentication failed" >> "$LOG_FILE"

# Monitor database connection anomalies
DB_CONNECTIONS=$(docker exec kanidm-postgres psql -U kanidm -d kanidm -t -c "SELECT count(*) FROM pg_stat_activity WHERE datname = 'kanidm';")

if [ "$DB_CONNECTIONS" -gt 10 ]; then
    echo "$(date): High database connection count: $DB_CONNECTIONS" >> "$LOG_FILE"
fi

# Alert on suspicious activity
if [ -s "$LOG_FILE" ]; then
    mail -s "Kanidm Security Alert" admin@yourdomain.com < "$LOG_FILE"
fi
```

### Health Checks

```bash
#!/bin/bash
# health_check.sh

# Check service health
if ! docker ps | grep -q "kanidm.*Up"; then
    echo "ALERT: Kanidm container is down"
    exit 1
fi

# Check database connectivity
if ! docker exec kanidm-postgres pg_isready -U kanidm -d kanidm; then
    echo "ALERT: PostgreSQL is not responding"
    exit 1
fi

# Check web interface
if ! curl -f -s https://auth.yourdomain.com > /dev/null; then
    echo "ALERT: Kanidm web interface unreachable"
    exit 1
fi

echo "All health checks passed"
```

## Compliance and Documentation

### Change Management

1. **Document all changes** in a change log
2. **Test configuration changes** in development first
3. **Backup before changes** with automated scripts
4. **Monitor after deployment** for issues

### Security Documentation

Keep records of:
- Password change dates
- Security incidents
- Configuration changes
- Access reviews
- Backup verifications

### Regular Security Reviews

Schedule monthly reviews:
- Access permissions audit
- Log analysis
- Configuration review
- Backup testing
- Vulnerability assessment

## Production Hardening

### System-Level Security

```bash
# Disable unnecessary services
sudo systemctl disable bluetooth
sudo systemctl disable avahi-daemon

# Configure automatic updates
sudo apt install unattended-upgrades
sudo dpkg-reconfigure -plow unattended-upgrades

# Set up fail2ban
sudo apt install fail2ban
sudo systemctl enable fail2ban
```

### Container Security

```yaml
# Additional security options for docker-compose.yml
security_opt:
  - no-new-privileges:true
read_only: true
tmpfs:
  - /tmp
  - /var/tmp
```

### Monitoring Integration

```bash
# Integrate with monitoring systems
# Export metrics for Prometheus
docker logs kanidm | grep metrics

# Send logs to centralized logging
docker logs kanidm | logger -t kanidm
```

## Incident Response

### Security Incident Procedure

1. **Isolate affected systems**
2. **Document the incident**
3. **Analyze logs and evidence**
4. **Implement fixes**
5. **Update security measures**
6. **Review and improve procedures**

### Emergency Contacts

Maintain updated contact information for:
- System administrators
- Security team
- Service providers
- Legal counsel (if required)

### Recovery Procedures

Test recovery procedures regularly:
- Password reset procedures
- Service restoration from backups
- Communication plans
- Escalation procedures
