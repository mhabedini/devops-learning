# Laravel Backend Application

Production-ready Laravel backend application with RESTful API, authentication, and database integration.

## Overview

This Laravel backend application provides:
- RESTful API with versioning
- User authentication using Sanctum
- Post and Comment management
- Database migrations and seeders
- Health check endpoints
- Docker containerization
- Kubernetes manifests
- GitOps deployment via ArgoCD

## Features

- **Authentication**: JWT-based authentication using Laravel Sanctum
- **API Versioning**: RESTful API with v1 versioning
- **Database**: MySQL with proper relationships and indexes
- **Testing**: Comprehensive test data seeders
- **Security**: Non-root container execution, security headers
- **Monitoring**: Health check endpoints and observability
- **Scalability**: Horizontal Pod Autoscaler and Pod Disruption Budget

## API Endpoints

### Health Check
- `GET /api/health` - Basic health check
- `GET /api/health/detailed` - Detailed health information

### Authentication
- `POST /api/v1/register` - User registration
- `POST /api/v1/login` - User login
- `POST /api/v1/logout` - User logout (authenticated)

### User Management
- `GET /api/v1/user` - Get user profile (authenticated)
- `PUT /api/v1/user` - Update user profile (authenticated)

### Posts
- `GET /api/v1/posts` - List all posts
- `POST /api/v1/posts` - Create new post (authenticated)
- `GET /api/v1/posts/{id}` - Get specific post
- `PUT /api/v1/posts/{id}` - Update post (authenticated)
- `DELETE /api/v1/posts/{id}` - Delete post (authenticated)
- `GET /api/v1/posts/{id}/comments` - Get post comments
- `POST /api/v1/posts/{id}/comments` - Add comment to post (authenticated)

## Configuration

### Environment Variables

Key environment variables for the application:

```bash
APP_NAME="Laravel Backend"
APP_ENV=production
APP_DEBUG=false
APP_KEY=base64:your-app-key-here

DB_CONNECTION=mysql
DB_HOST=mysql-service
DB_PORT=3306
DB_DATABASE=laravel
DB_USERNAME=laravel
DB_PASSWORD=secret

CACHE_DRIVER=redis
REDIS_HOST=redis-service
REDIS_PORT=6379
```

### Secrets

The application requires the following Kubernetes secrets:
- `laravel-secrets`: Contains APP_KEY, DB_USERNAME, DB_PASSWORD

## Deployment

### Prerequisites

- Kubernetes cluster with ArgoCD installed
- MySQL database (can be deployed separately)
- Redis cache (can be deployed separately)
- Ingress controller (nginx recommended)
- cert-manager for TLS certificates

### Deployment Steps

1. **Build Docker Image**:
   ```bash
   docker build -t laravel-backend:latest .
   ```

2. **Push to Registry**:
   ```bash
   docker tag laravel-backend:latest your-registry/laravel-backend:latest
   docker push your-registry/laravel-backend:latest
   ```

3. **Update Application Configuration**:
   - Update the `repoURL` in `application.yaml` to point to your Git repository
   - Update the Docker image reference in the Kubernetes manifests

4. **Apply GitOps Configuration**:
   ```bash
   kubectl apply -f gitops/apps/laravel-backend/application.yaml
   ```

5. **Configure DNS**:
   - Point `api.example.com` to your ingress controller IP
   - Update the ingress host in the Kubernetes manifests

## Security

### Container Security
- Non-root user execution (UID 1000)
- Minimal base image (Alpine Linux)
- Security headers configured in nginx
- Health check endpoints for monitoring

### Network Security
- Network policies restrict ingress/egress traffic
- TLS encryption via cert-manager
- Security headers in application responses

### Application Security
- Laravel Sanctum for API authentication
- Input validation and sanitization
- SQL injection prevention via Eloquent ORM
- XSS protection headers

## Monitoring

### Health Checks
- Kubernetes liveness and readiness probes
- Application health endpoints
- Container health checks

### Metrics
- Horizontal Pod Autoscaler based on CPU and memory
- Resource requests and limits configured
- Pod Disruption Budget for availability

## Scaling

### Horizontal Scaling
- HPA configured for 3-10 replicas
- CPU threshold: 70%
- Memory threshold: 80%

### High Availability
- Minimum 2 replicas maintained
- Pod Disruption Budget prevents simultaneous pod termination
- Multi-zone deployment support

## Storage

### Persistent Storage
- 10Gi persistent volume for application storage
- ReadWriteMany access mode for shared storage
- local-path storage class (update as needed)

## Dependencies

### External Services
- MySQL database for data persistence
- Redis for caching and session storage
- Ingress controller for external access

### Internal Components
- nginx as web server
- PHP-FPM for application processing
- Supervisor for process management

## Maintenance

### Updates
- Rolling updates supported
- Zero-downtime deployments via ArgoCD
- Automated rollback on failure

### Backup
- Database backup strategy required
- Persistent volume backup recommended
- Application logs to stdout for aggregation

## Troubleshooting

### Common Issues
1. **Database Connection**: Check MySQL service and credentials
2. **Redis Connection**: Verify Redis service availability
3. **Storage Permissions**: Ensure proper volume permissions
4. **Ingress Issues**: Check ingress controller and DNS configuration

### Debug Commands
```bash
# Check pod status
kubectl get pods -n laravel-backend

# View logs
kubectl logs -f deployment/laravel-backend -n laravel-backend

# Check service endpoints
kubectl get svc -n laravel-backend

# Test health endpoint
kubectl port-forward svc/laravel-backend-service 8000:8000 -n laravel-backend
curl http://localhost:8000/api/health
```

## Development

For local development, use the provided Docker Compose configuration:

```bash
docker-compose up -d
```

This will start:
- Laravel application on port 8000
- MySQL database on port 3306
- Redis cache on port 6379