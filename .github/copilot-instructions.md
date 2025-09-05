# GitHub Copilot Instructions for Kanidm SSO Stack

This repository contains a production-ready Docker Compose stack for Kanidm identity management system.

## Project Overview

**Purpose**: Provide a modern, secure Single Sign-On (SSO) solution using Kanidm without LDAP complexity
**Technology**: Docker Compose, Kanidm, PostgreSQL, Nginx Proxy Manager integration
**Target Users**: System administrators, DevOps engineers, self-hosted service enthusiasts

## Code Style and Standards

### Shell Scripts
- Use `#!/bin/bash` shebang
- Include `set -e` for error handling
- Use descriptive function names with snake_case
- Add comments for complex logic
- Include emoji indicators for user feedback (✓, ⚠, ❌, 🔧, 🚀)
- Validate inputs and provide meaningful error messages

### Docker Compose
- Use version '3.8' for modern Docker Compose features
- Group related services logically
- Include health checks for databases
- Use named volumes for persistent data
- Implement proper network segregation (default vs external networks)
- Document environment variables with defaults

### TOML Configuration
- Use clear section names and comments
- Include examples and explanations
- Support environment variable substitution
- Provide sensible defaults

### Documentation
- Write clear, actionable documentation
- Include complete examples
- Provide troubleshooting sections
- Use consistent formatting and structure
- Include security considerations

## Architecture Patterns

### Network Security
- PostgreSQL: Internal network only (`default`)
- Kanidm: Both internal and external networks (`default` + `npm_nw`)
- External access only through reverse proxy

### Secrets Management
- Use Docker Secrets for sensitive data
- Store secrets in `/opt/{stack_name}/secrets/`
- Set proper file permissions (600 for files, 700 for directories)
- Support both secrets and environment variables as fallback

### Environment Variables
- Required variables: `KANIDM_DOMAIN`, `KANIDM_ORIGIN`, `STACK_NAME`
- Optional variables with sensible defaults
- Use `${VAR:-default}` syntax in templates
- Group variables logically (core, database, security, etc.)

## File Organization

```
├── docker-compose.yml           # Main production configuration
├── docker-compose-sqlite.yml    # Development/testing configuration
├── config/
│   ├── *.toml.template         # Configuration templates
│   └── *.toml                  # Static configurations
├── scripts/
│   └── entrypoint.sh           # Container initialization
└── docs/
    ├── deployment.md           # Detailed deployment guide
    ├── quickstart.md           # Quick setup instructions
    ├── security.md             # Security recommendations
    ├── configuration.md        # Configuration reference
    └── integration.md          # Service integration guide
```

## Common Tasks and Solutions

### Adding New Service Integration
1. Document OIDC endpoints in integration.md
2. Provide complete configuration examples
3. Include Kanidm application setup steps
4. Add troubleshooting section

### Configuration Changes
1. Update template files with new variables
2. Document variables in configuration.md
3. Update docker-compose environment section
4. Add validation in entrypoint script if needed

### Security Improvements
1. Document in security.md
2. Provide implementation examples
3. Include verification steps
4. Consider backward compatibility

## Key Functions and Components

### entrypoint.sh Functions
- `read_secret()`: Load Docker secrets into environment variables
- `substitute_env_vars()`: Process configuration templates
- `init_kanidm()`: Initialize and validate Kanidm setup

### Docker Compose Services
- `postgres`: Database with health checks and internal network only
- `kanidm`: Main service with dual network access and secrets

### Configuration Templates
- Support `${VAR:-default}` syntax
- Include comprehensive comments
- Cover all major use cases

## Security Considerations

### Always Consider
- Principle of least privilege
- Secure defaults
- Input validation
- Error handling without information leakage
- Regular security updates
- Backup and recovery procedures

### Never Do
- Store secrets in plain text
- Expose database ports externally
- Use weak default passwords
- Skip input validation
- Ignore security warnings

## Testing and Validation

### Before Committing
- Test Docker Compose configurations
- Validate TOML syntax
- Check shell script syntax with shellcheck
- Test environment variable substitution
- Verify documentation accuracy

### Integration Testing
- Test with fresh deployment
- Verify OIDC flows with real services
- Check backup and recovery procedures
- Validate security configurations

## Error Handling

### Shell Scripts
- Use meaningful exit codes
- Provide helpful error messages
- Include suggestions for resolution
- Log important operations

### Docker Compose
- Include health checks
- Set restart policies appropriately
- Use depends_on with conditions
- Handle service dependencies

## Performance Considerations

### Database Optimization
- Use appropriate PostgreSQL configuration
- Implement regular backup strategies
- Monitor resource usage
- Plan for scaling

### Container Resources
- Set reasonable resource limits
- Use multi-stage builds where applicable
- Optimize image sizes
- Consider caching strategies

## Maintenance Guidelines

### Regular Tasks
- Update base images
- Review security advisories
- Test backup procedures
- Update documentation
- Review and rotate secrets

### Version Management
- Use semantic versioning for releases
- Maintain backward compatibility
- Document breaking changes
- Provide migration guides

## Common Patterns

### Environment Variable Handling
```bash
# Always provide defaults and validation
VARIABLE=${VARIABLE:-default_value}
if [ -z "$REQUIRED_VAR" ]; then
    echo "Error: REQUIRED_VAR is required"
    exit 1
fi
```

### Docker Secrets Integration
```bash
# Safe secret reading with fallback
if [ -f "/run/secrets/secret_name" ]; then
    SECRET=$(cat "/run/secrets/secret_name")
else
    SECRET=${ENV_VAR:-}
fi
```

### Configuration Template Processing
```bash
# Use envsubst for variable substitution
envsubst < template.toml > config.toml
```

## Documentation Standards

### Structure
- Start with clear purpose statement
- Include prerequisites
- Provide step-by-step instructions
- Add troubleshooting section
- Include relevant examples

### Code Examples
- Use realistic values
- Include complete configurations
- Explain non-obvious settings
- Provide verification steps

### Security Sections
- Always include security considerations
- Provide specific recommendations
- Include verification commands
- Document potential risks

This file helps GitHub Copilot understand the project structure, coding standards, and architectural decisions to provide more accurate and contextually appropriate suggestions.
