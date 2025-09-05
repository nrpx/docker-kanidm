# Contributing to Kanidm SSO Stack

Thank you for your interest in contributing to the Kanidm SSO Stack! This guide will help you get started with contributing to this project.

## Code of Conduct

This project and everyone participating in it is governed by our Code of Conduct. By participating, you are expected to uphold this code.

## How Can I Contribute?

### Reporting Bugs

Before creating bug reports, please check the existing issues to avoid duplicates. When you create a bug report, please include as many details as possible:

- **Use a clear and descriptive title**
- **Describe the exact steps which reproduce the problem**
- **Provide specific examples to demonstrate the steps**
- **Describe the behavior you observed after following the steps**
- **Explain which behavior you expected to see instead and why**
- **Include screenshots if applicable**

### Suggesting Enhancements

Enhancement suggestions are tracked as GitHub issues. When creating an enhancement suggestion, please include:

- **Use a clear and descriptive title**
- **Provide a step-by-step description of the suggested enhancement**
- **Provide specific examples to demonstrate the enhancement**
- **Describe the current behavior and explain which behavior you expected to see instead**
- **Explain why this enhancement would be useful**

### Contributing Code

#### Development Environment Setup

1. **Fork the repository** and clone your fork
2. **Install dependencies**:
   ```bash
   # Ensure you have Docker and Docker Compose installed
   docker --version
   docker-compose --version
   ```
3. **Create a feature branch**:
   ```bash
   git checkout -b feature/your-feature-name
   ```

#### Development Guidelines

##### Code Style

- **Shell Scripts**: Follow the existing style with descriptive function names, proper error handling, and meaningful comments
- **Docker Compose**: Use consistent formatting, include health checks, and document environment variables
- **Documentation**: Write clear, actionable documentation with complete examples

##### Testing

Before submitting a pull request, please ensure:

- **All existing tests pass**
- **New functionality includes appropriate tests**
- **Documentation is updated for any changes**
- **Code follows the established patterns**

Test your changes:

```bash
# Test Docker Compose configuration
docker-compose config

# Test with a fresh deployment
docker-compose up -d
docker-compose logs

# Test environment variable substitution
docker exec kanidm cat /data/config/server.toml

# Test secrets functionality
docker exec kanidm ls -la /run/secrets/
```

#### Pull Request Process

1. **Update documentation** for any changes in functionality
2. **Add tests** for new features
3. **Update the README.md** if necessary
4. **Ensure the PR description clearly describes the problem and solution**
5. **Link any relevant issues** in the PR description

##### Pull Request Template

When creating a pull request, please use this template:

```markdown
## Description
Brief description of the changes made.

## Type of Change
- [ ] Bug fix (non-breaking change which fixes an issue)
- [ ] New feature (non-breaking change which adds functionality)
- [ ] Breaking change (fix or feature that would cause existing functionality to not work as expected)
- [ ] Documentation update

## Testing
- [ ] I have tested these changes locally
- [ ] I have updated documentation as needed
- [ ] I have added tests for new functionality

## Related Issues
Fixes #(issue number)

## Screenshots (if applicable)
Add screenshots to help explain your changes.
```

### Improving Documentation

Documentation improvements are always welcome! This includes:

- **Fixing typos and grammatical errors**
- **Adding examples and clarifications**
- **Improving organization and structure**
- **Adding new integration guides**
- **Updating outdated information**

## Project Structure

Understanding the project structure will help you contribute effectively:

```
├── docker-compose.yml           # Main production configuration
├── docker-compose-sqlite.yml    # Development configuration
├── config/
│   ├── kanidm-server.toml.template  # Configuration template
│   ├── kanidm-server.toml           # Static PostgreSQL config
│   └── kanidm-server-sqlite.toml    # Static SQLite config
├── scripts/
│   └── entrypoint.sh            # Environment variable substitution
├── docs/
│   ├── deployment.md            # Deployment guide
│   ├── quickstart.md            # Quick start guide
│   ├── security.md              # Security guidelines
│   ├── configuration.md         # Configuration reference
│   └── integration.md           # Service integration guide
└── .github/
    ├── copilot-instructions.md  # GitHub Copilot guidance
    └── CONTRIBUTING.md          # This file
```

## Architectural Decisions

When contributing, please keep these architectural principles in mind:

### Security First
- Use Docker Secrets for sensitive data
- Implement proper network segregation
- Follow least privilege principles
- Validate all inputs

### Simplicity
- Prefer clear, simple solutions over complex ones
- Use established patterns and conventions
- Document any complexity that's necessary

### Portability
- Support multiple deployment environments
- Use environment variables for configuration
- Provide clear migration paths

### Reliability
- Include proper error handling
- Implement health checks
- Design for failure scenarios

## Commit Messages

Please use clear and descriptive commit messages:

```
feat: add support for custom OAuth scopes
fix: resolve PostgreSQL connection timeout issue
docs: update integration guide for Grafana
refactor: improve entrypoint script error handling
```

Use these prefixes:
- `feat:` for new features
- `fix:` for bug fixes
- `docs:` for documentation changes
- `refactor:` for code refactoring
- `test:` for adding tests
- `chore:` for maintenance tasks

## Release Process

Releases follow semantic versioning (SemVer):

- **MAJOR**: Incompatible API changes
- **MINOR**: Backwards-compatible functionality additions
- **PATCH**: Backwards-compatible bug fixes

## Getting Help

If you need help with contributing:

- **Check existing issues** for similar questions
- **Create a new issue** with the "question" label
- **Join discussions** in existing issues and pull requests

## Recognition

Contributors will be recognized in several ways:

- **Listed in the README** contributors section
- **Mentioned in release notes** for significant contributions
- **GitHub contributor badge** on the repository

## License

By contributing to this project, you agree that your contributions will be licensed under the same MIT License that covers the project.

Thank you for contributing to making Kanidm SSO Stack better for everyone!
