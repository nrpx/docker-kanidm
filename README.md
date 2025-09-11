# Docker Kanidm

A production-ready Docker Compose stack for [Kanidm](https://kanidm.com/) - a modern, secure identity management system that provides Single Sign-On (SSO) without the complexity of traditional LDAP solutions.

## Features

- 🔐 **Modern Identity Management** - OAuth2/OIDC without LDAP complexity
- 🐳 **Docker-Ready** - Production-ready Docker Compose configurations with scratch-compatible init containers
- 🔒 **Security-First** - Docker Secrets integration and secure password generation
- ⚙️ **Environment-Driven** - Flexible configuration through environment variables
- 🌐 **Reverse Proxy Ready** - Optimized for Nginx Proxy Manager integration
- 📊 **Database Options** - PostgreSQL (production) or SQLite (development)
- 🚀 **Portainer Compatible** - Ready-to-deploy stack configurations
- 🔧 **Scratch-Compatible** - Solved scratch image limitations with init containers

## Architecture

This stack uses an innovative approach to handle the limitations of Kanidm's scratch-based Docker image:

- **Init Container**: Alpine-based container handles configuration generation and database readiness
- **Main Container**: Minimal Kanidm server runs with pre-generated configuration
- **Clean Separation**: Configuration logic is isolated from the main service

## Quick Start

### 1. Generate Secure Passwords

```bash
# Create secrets directory
sudo mkdir -p /opt/kanidm/secrets

# Generate secure random passwords
POSTGRES_PASSWORD=$(openssl rand -base64 32 | tr -d "=+/" | cut -c1-25)
ADMIN_PASSWORD=$(openssl rand -base64 32 | tr -d "=+/" | cut -c1-25)

# Create secret files
echo "$POSTGRES_PASSWORD" | sudo tee /opt/kanidm/secrets/postgres_password
echo "$ADMIN_PASSWORD" | sudo tee /opt/kanidm/secrets/admin_password

# Important: Save these passwords!
echo "PostgreSQL: $POSTGRES_PASSWORD"
echo "Admin: $ADMIN_PASSWORD"

# Set proper permissions
sudo chmod 600 /opt/kanidm/secrets/*
```

### 2. Prepare Configuration Files

```bash
sudo mkdir -p /opt/kanidm/scripts
sudo cp scripts/*.sh /opt/kanidm/scripts/
sudo cp config/kanidm-server.toml.template /opt/kanidm/scripts/
sudo chmod +x /opt/kanidm/scripts/*.sh
```

### 3. Deploy with Docker Compose

```bash
# Clone repository
git clone <repository-url>
cd docker-kanidm

# Set environment variables
export KANIDM_DOMAIN=auth.yourdomain.com
export KANIDM_ORIGIN=https://auth.yourdomain.com

# Start the stack
docker-compose up -d

# Setup admin account
./scripts/setup-admin.sh
```

### 4. Deploy with Portainer

1. Create a new stack in Portainer named `kanidm`
2. Copy the contents of `docker-compose.yml`
3. Set environment variables:

```env
KANIDM_DOMAIN=auth.yourdomain.com
KANIDM_ORIGIN=https://auth.yourdomain.com
```

4. Deploy the stack
5. Run admin setup: `./scripts/setup-admin.sh`

### 5. Configure Nginx Proxy Manager

Add a new Proxy Host:
- **Domain**: `auth.yourdomain.com`
- **Scheme**: `https`
- **Forward Hostname/IP**: `kanidm`
- **Forward Port**: `8443`
- **SSL Certificate**: Your SSL certificate

## Post-Installation

After deployment, access your Kanidm instance:
- **URL**: `https://auth.yourdomain.com`
- **Username**: `admin`
- **Password**: (from `/opt/kanidm/secrets/admin_password`)

## Documentation

- 📖 [Deployment Guide](docs/deployment.md) - Detailed deployment instructions
- 🚀 [Quick Start Guide](docs/quickstart.md) - Get up and running quickly
- 🔒 [Security Guidelines](docs/security.md) - Security best practices
- 🔧 [Configuration Reference](docs/configuration.md) - All configuration options
- 🌐 [Service Integration](docs/integration.md) - Integrate with other services

## Support

- 📚 [Kanidm Documentation](https://kanidm.github.io/kanidm/)
- 💬 [GitHub Issues](https://github.com/yourusername/docker-kanidm/issues)
- 🗨️ [Discussions](https://github.com/yourusername/docker-kanidm/discussions)

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Contributing

Contributions are welcome! Please read our [Contributing Guide](.github/CONTRIBUTING.md) for details.
