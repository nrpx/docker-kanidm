# Service Integration Guide

Learn how to integrate various services with Kanidm SSO using OAuth2/OIDC authentication.

## Overview

Kanidm provides modern OAuth2 and OpenID Connect (OIDC) authentication that can be integrated with a wide variety of services. This guide covers the most common integrations for self-hosted applications.

## General Integration Process

1. **Create OAuth2 Application** in Kanidm admin interface
2. **Configure the service** to use Kanidm as authentication provider
3. **Set up user groups** and permissions as needed
4. **Test authentication** flow

## Kanidm Configuration

### Creating OAuth2 Applications

Access the Kanidm admin interface at `https://auth.yourdomain.com` and:

1. Login with admin credentials
2. Navigate to **Applications** → **OAuth2**
3. Click **Create New Application**
4. Configure application settings:
   - **Name**: Service name (e.g., "Nextcloud")
   - **Client ID**: Unique identifier (e.g., "nextcloud")
   - **Redirect URIs**: Service callback URLs
   - **Scopes**: Required permissions

### Standard OIDC Endpoints

Kanidm provides standard OIDC endpoints:

- **Authorization**: `https://auth.yourdomain.com/ui/oauth2/authorise`
- **Token**: `https://auth.yourdomain.com/oauth2/token`
- **UserInfo**: `https://auth.yourdomain.com/oauth2/openid_userinfo`
- **Discovery**: `https://auth.yourdomain.com/.well-known/openid_configuration`

## Service Integrations

### Nextcloud

Nextcloud supports OIDC authentication through the `user_oidc` app.

#### Installation

```bash
# Install OIDC app in Nextcloud
sudo -u www-data php occ app:install user_oidc
sudo -u www-data php occ app:enable user_oidc
```

#### Configuration

Add to Nextcloud `config/config.php`:

```php
'user_oidc' => [
    'providers' => [
        'kanidm' => [
            'id' => 'kanidm',
            'title' => 'Kanidm SSO',
            'authorizeUrl' => 'https://auth.yourdomain.com/ui/oauth2/authorise',
            'tokenUrl' => 'https://auth.yourdomain.com/oauth2/token',
            'userInfoUrl' => 'https://auth.yourdomain.com/oauth2/openid_userinfo',
            'logoutUrl' => 'https://auth.yourdomain.com/ui/logout',
            'clientId' => 'nextcloud',
            'clientSecret' => 'your_client_secret',
            'scope' => 'openid profile email',
            'discoveryUrl' => 'https://auth.yourdomain.com/.well-known/openid_configuration',
        ],
    ],
],
```

#### Kanidm Application Settings

- **Client ID**: `nextcloud`
- **Redirect URIs**: `https://nextcloud.yourdomain.com/apps/user_oidc/code`
- **Scopes**: `openid`, `profile`, `email`

### Vaultwarden

Vaultwarden supports SSO through environment variables.

#### Configuration

Add to Vaultwarden environment:

```env
# Enable SSO
SSO_ENABLED=true

# OIDC Configuration
SSO_AUTHORITY=https://auth.yourdomain.com
SSO_CLIENT_ID=vaultwarden
SSO_CLIENT_SECRET=your_client_secret
SSO_SCOPES=openid profile email

# Optional: SSO organization mapping
SSO_ORGANIZATIONS_INVITE=true
SSO_DEBUG_TOKENS=false
```

#### Docker Compose Example

```yaml
services:
  vaultwarden:
    image: vaultwarden/server:latest
    environment:
      - SSO_ENABLED=true
      - SSO_AUTHORITY=https://auth.yourdomain.com
      - SSO_CLIENT_ID=vaultwarden
      - SSO_CLIENT_SECRET_FILE=/run/secrets/vaultwarden_sso_secret
    secrets:
      - vaultwarden_sso_secret
```

#### Kanidm Application Settings

- **Client ID**: `vaultwarden`
- **Redirect URIs**: `https://vaultwarden.yourdomain.com/identity/connect/oidc-signin`
- **Scopes**: `openid`, `profile`, `email`

### Portainer

Portainer supports OAuth2 authentication in Business Edition.

#### Configuration

1. Navigate to **Settings** → **Authentication**
2. Select **OAuth** authentication
3. Configure OAuth settings:

```
Authorization URL: https://auth.yourdomain.com/ui/oauth2/authorise
Access Token URL: https://auth.yourdomain.com/oauth2/token
Resource URL: https://auth.yourdomain.com/oauth2/openid_userinfo
Redirect URL: https://portainer.yourdomain.com/
Client ID: portainer
Client Secret: your_client_secret
Scopes: openid profile email
```

#### Kanidm Application Settings

- **Client ID**: `portainer`
- **Redirect URIs**: `https://portainer.yourdomain.com/`
- **Scopes**: `openid`, `profile`, `email`

### Grafana

Grafana has excellent OIDC support with automatic user provisioning.

#### Configuration

Add to Grafana configuration file (`grafana.ini`):

```ini
[auth.generic_oauth]
enabled = true
name = Kanidm
allow_sign_up = true
client_id = grafana
client_secret = your_client_secret
scopes = openid profile email
auth_url = https://auth.yourdomain.com/ui/oauth2/authorise
token_url = https://auth.yourdomain.com/oauth2/token
api_url = https://auth.yourdomain.com/oauth2/openid_userinfo
allow_assign_grafana_admin = true
role_attribute_path = contains(groups[*], 'grafana_admin') && 'Admin' || contains(groups[*], 'grafana_editor') && 'Editor' || 'Viewer'
```

#### Docker Compose Example

```yaml
services:
  grafana:
    image: grafana/grafana:latest
    environment:
      - GF_AUTH_GENERIC_OAUTH_ENABLED=true
      - GF_AUTH_GENERIC_OAUTH_NAME=Kanidm
      - GF_AUTH_GENERIC_OAUTH_CLIENT_ID=grafana
      - GF_AUTH_GENERIC_OAUTH_CLIENT_SECRET_FILE=/run/secrets/grafana_oauth_secret
      - GF_AUTH_GENERIC_OAUTH_SCOPES=openid profile email
      - GF_AUTH_GENERIC_OAUTH_AUTH_URL=https://auth.yourdomain.com/ui/oauth2/authorise
      - GF_AUTH_GENERIC_OAUTH_TOKEN_URL=https://auth.yourdomain.com/oauth2/token
      - GF_AUTH_GENERIC_OAUTH_API_URL=https://auth.yourdomain.com/oauth2/openid_userinfo
    secrets:
      - grafana_oauth_secret
```

#### Kanidm Application Settings

- **Client ID**: `grafana`
- **Redirect URIs**: `https://grafana.yourdomain.com/login/generic_oauth`
- **Scopes**: `openid`, `profile`, `email`, `groups`

### Bookstack

BookStack supports OIDC authentication for user management.

#### Configuration

Add to BookStack `.env` file:

```env
# OIDC Configuration
AUTH_METHOD=oidc
OIDC_NAME=Kanidm
OIDC_DISPLAY_NAME_CLAIMS=name
OIDC_CLIENT_ID=bookstack
OIDC_CLIENT_SECRET=your_client_secret
OIDC_ISSUER=https://auth.yourdomain.com
OIDC_PUBLIC_KEY=
OIDC_AUTH_ENDPOINT=https://auth.yourdomain.com/ui/oauth2/authorise
OIDC_TOKEN_ENDPOINT=https://auth.yourdomain.com/oauth2/token
OIDC_USERINFO_ENDPOINT=https://auth.yourdomain.com/oauth2/openid_userinfo
```

#### Kanidm Application Settings

- **Client ID**: `bookstack`
- **Redirect URIs**: `https://bookstack.yourdomain.com/oidc/callback`
- **Scopes**: `openid`, `profile`, `email`

### Authentik

Authentik can use Kanidm as an external OIDC provider.

#### Configuration

1. Create **OIDC Provider** in Authentik
2. Set provider configuration:

```
Provider Type: OpenID Connect
Authorization URL: https://auth.yourdomain.com/ui/oauth2/authorise
Token URL: https://auth.yourdomain.com/oauth2/token
UserInfo URL: https://auth.yourdomain.com/oauth2/openid_userinfo
Client ID: authentik
Client Secret: your_client_secret
Scopes: openid profile email
```

#### Kanidm Application Settings

- **Client ID**: `authentik`
- **Redirect URIs**: `https://authentik.yourdomain.com/source/oauth/callback/kanidm/`
- **Scopes**: `openid`, `profile`, `email`

### Outline

Outline wiki supports OIDC authentication.

#### Configuration

Add to Outline environment variables:

```env
# OIDC Configuration
OIDC_CLIENT_ID=outline
OIDC_CLIENT_SECRET=your_client_secret
OIDC_AUTH_URI=https://auth.yourdomain.com/ui/oauth2/authorise
OIDC_TOKEN_URI=https://auth.yourdomain.com/oauth2/token
OIDC_USERINFO_URI=https://auth.yourdomain.com/oauth2/openid_userinfo
OIDC_USERNAME_CLAIM=preferred_username
OIDC_DISPLAY_NAME=Kanidm SSO
OIDC_SCOPES=openid profile email
```

#### Kanidm Application Settings

- **Client ID**: `outline`
- **Redirect URIs**: `https://outline.yourdomain.com/auth/oidc.callback`
- **Scopes**: `openid`, `profile`, `email`

## Advanced Configuration

### Group-Based Access Control

Configure groups in Kanidm for role-based access:

```bash
# Create service-specific groups
kanidm group create grafana_admin
kanidm group create grafana_editor
kanidm group create nextcloud_users

# Add users to groups
kanidm group add_members grafana_admin john.doe
kanidm group add_members nextcloud_users jane.smith
```

### Custom Claims and Scopes

For advanced integrations, you can configure custom claims:

1. **Create custom attributes** in Kanidm
2. **Map attributes to OAuth scopes**
3. **Configure service** to request specific scopes

### Single Logout (SLO)

Configure single logout for enhanced security:

```
Logout URL: https://auth.yourdomain.com/ui/logout
Post-logout Redirect: https://service.yourdomain.com/logged-out
```

## Troubleshooting

### Common Issues

#### Redirect URI Mismatch
```
Error: redirect_uri_mismatch
Solution: Ensure redirect URI in service matches Kanidm application configuration
```

#### Invalid Client
```
Error: invalid_client
Solution: Verify client ID and secret are correctly configured
```

#### Scope Not Allowed
```
Error: invalid_scope
Solution: Check that requested scopes are enabled in Kanidm application
```

### Debug Mode

Enable debug logging in services to troubleshoot OIDC issues:

```env
# Grafana
GF_LOG_LEVEL=debug

# Vaultwarden
LOG_LEVEL=debug
SSO_DEBUG_TOKENS=true

# General debugging
RUST_LOG=debug
```

### Testing OIDC Flow

Use tools to test OIDC configuration:

```bash
# Test OIDC discovery
curl https://auth.yourdomain.com/.well-known/openid_configuration

# Validate JWT tokens
jwt-cli decode your_jwt_token

# Test userinfo endpoint
curl -H "Authorization: Bearer your_access_token" \
     https://auth.yourdomain.com/oauth2/openid_userinfo
```

## Security Considerations

### Client Secret Management

- **Store secrets securely** using Docker secrets or environment files
- **Rotate secrets regularly** (every 6 months)
- **Use different secrets** for each service
- **Monitor secret usage** in Kanidm logs

### Scope Limitation

- **Request minimal scopes** required for functionality
- **Avoid overprivileged access** to user data
- **Regular scope audits** for each application

### Network Security

- **Use HTTPS only** for all OIDC communications
- **Validate certificates** in service configurations
- **Implement proper CORS** policies where applicable

## Best Practices

### User Experience

- **Consistent branding** across all SSO-enabled services
- **Clear logout procedures** with single sign-out
- **Helpful error messages** for authentication failures

### Monitoring

- **Log authentication events** in both Kanidm and services
- **Monitor failed login attempts** for security threats
- **Track service usage** through OAuth metrics

### Maintenance

- **Regular testing** of authentication flows
- **Backup OAuth configurations** with other system backups
- **Document integration changes** for team knowledge

## Migration from Other SSO Solutions

### From LDAP

1. **Export user data** from existing LDAP
2. **Import users** into Kanidm
3. **Reconfigure services** to use OIDC instead of LDAP
4. **Test authentication** for each service

### From Keycloak

1. **Export realm configuration** from Keycloak
2. **Create equivalent applications** in Kanidm
3. **Update service configurations** with new endpoints
4. **Migrate user groups** and permissions

### From Authelia

1. **Document current integrations** and configurations
2. **Replace Authelia endpoints** with Kanidm OIDC
3. **Update access control rules** in reverse proxy
4. **Test all authentication flows**
