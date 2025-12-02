# GitLab CI/CD Configuration

This directory contains GitLab CI/CD pipeline configurations for automated building, testing, and deployment.

## Structure

```
gitlab-ci/
├── .gitlab-ci.yml          # Main pipeline configuration
├── templates/              # Reusable pipeline templates
│   ├── build.yml          # Build stage templates
│   ├── test.yml           # Test stage templates
│   ├── deploy.yml         # Deploy stage templates
│   └── security.yml       # Security scanning templates
└── env/                    # Environment-specific variables
    └── dev.env            # Development environment variables
```

## Pipeline Stages

### 1. Validate
- Code linting
- Format checking
- Configuration validation

### 2. Build
- Docker image building
- Multi-architecture support
- Image tagging and pushing to registry

### 3. Test
- Unit tests
- Integration tests
- API tests
- Performance tests
- Code coverage reporting

### 4. Security
- Container vulnerability scanning
- Dependency security checks
- Secret detection
- Infrastructure security scanning
- License compliance
- SAST/DAST testing

### 5. Deploy
- Automated deployment to development (on main branch)
- Manual deployment to staging (on tags)
- Manual deployment to production (on tags)
- Blue-green deployment strategy
- Database migrations
- Rollback capabilities

### 6. Cleanup
- Resource cleanup
- Artifact cleanup

## Environment Configuration

### Development
- Automatic deployment on main branch
- Uses development environment variables
- Development Kubernetes cluster

### Staging
- Manual deployment on tags
- Production-like environment
- Staging Kubernetes cluster

### Production
- Manual deployment on tags
- Production Kubernetes cluster
- Blue-green deployment
- Zero-downtime deployments

## Security Features

- Container vulnerability scanning with Trivy
- Dependency scanning with Semgrep
- Secret detection with TruffleHog
- Infrastructure scanning with Checkov
- License compliance with FOSSA
- SAST with SonarQube
- DAST with OWASP ZAP

## Usage

### Setting up GitLab CI/CD

1. Configure GitLab CI/CD variables:
   - `CI_REGISTRY_USER` - Docker registry username
   - `CI_REGISTRY_PASSWORD` - Docker registry password
   - `KUBE_CONFIG_DEV` - Development Kubernetes config
   - `KUBE_CONFIG_STAGING` - Staging Kubernetes config
   - `KUBE_CONFIG_PROD` - Production Kubernetes config
   - `ARGOCD_SERVER_*` - ArgoCD server URLs
   - `ARGOCD_AUTH_TOKEN_*` - ArgoCD authentication tokens

2. Configure environment variables in `gitlab-ci/env/` directory

3. Push changes to trigger the pipeline

### Manual Deployment

For staging and production environments, deployments are manual:

1. Create a tag: `git tag v1.0.0`
2. Push the tag: `git push origin v1.0.0`
3. Go to GitLab CI/CD pipelines
4. Find the pipeline for your tag
5. Click "Play" on the deploy:staging or deploy:prod job

### Rollback

In case of issues, you can rollback:

1. Go to GitLab CI/CD pipelines
2. Find the deployment pipeline
3. Click "Play" on the deploy:rollback job
4. Specify the deployment name and namespace

## Best Practices

1. **Branch Protection**: Protect your main branch and require merge requests
2. **Code Review**: Require code review before merging
3. **Security Scanning**: Enable all security scanning jobs
4. **Testing**: Maintain high test coverage
5. **Monitoring**: Set up monitoring and alerting
6. **Documentation**: Keep documentation up to date