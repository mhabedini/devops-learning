# Next.js Frontend Application

Production-ready Next.js frontend application with TypeScript, Tailwind CSS, and modern web development practices.

## Overview

This Next.js frontend application provides:
- Modern React application with TypeScript
- Tailwind CSS for styling
- App Router architecture
- Health check endpoints
- Docker containerization
- Kubernetes manifests
- GitOps deployment via ArgoCD

## Features

- **Modern Stack**: Next.js 14 with TypeScript and Tailwind CSS
- **Performance**: Optimized builds with SWC minification
- **Security**: Security headers and non-root container execution
- **Scalability**: Horizontal Pod Autoscaler and Pod Disruption Budget
- **Monitoring**: Health check endpoints and observability
- **Development**: Hot reload and development-friendly configuration

## Architecture

### Technology Stack
- **Framework**: Next.js 14 with App Router
- **Language**: TypeScript
- **Styling**: Tailwind CSS
- **Build Tool**: SWC for fast compilation
- **Container**: Node.js 18 Alpine Linux

### Project Structure
```
src/
├── app/
│   ├── api/health/route.ts    # Health check endpoint
│   ├── layout.tsx             # Root layout
│   ├── page.tsx               # Home page
│   └── globals.css            # Global styles
└── ...
```

## Configuration

### Environment Variables

Key environment variables for the application:

```bash
NODE_ENV=production
NEXT_PUBLIC_API_URL=https://api.example.com
NEXT_PUBLIC_APP_NAME=NextJS Frontend
```

### Next.js Configuration

The application is configured with:
- Standalone output for optimized Docker images
- Security headers (X-Frame-Options, X-Content-Type-Options, Referrer-Policy)
- Disabled telemetry for privacy
- SWC minification for performance

## Deployment

### Prerequisites

- Kubernetes cluster with ArgoCD installed
- Ingress controller (nginx recommended)
- cert-manager for TLS certificates
- Backend API service (Laravel backend)

### Deployment Steps

1. **Build Docker Image**:
   ```bash
   docker build -t nextjs-frontend:latest .
   ```

2. **Push to Registry**:
   ```bash
   docker tag nextjs-frontend:latest your-registry/nextjs-frontend:latest
   docker push your-registry/nextjs-frontend:latest
   ```

3. **Update Application Configuration**:
   - Update the `repoURL` in `application.yaml` to point to your Git repository
   - Update the Docker image reference in the Kubernetes manifests
   - Update the API URL in the ConfigMap

4. **Apply GitOps Configuration**:
   ```bash
   kubectl apply -f gitops/apps/nextjs-frontend/application.yaml
   ```

5. **Configure DNS**:
   - Point `app.example.com` to your ingress controller IP
   - Update the ingress host in the Kubernetes manifests

## Development

### Local Development

For local development, use the provided Docker Compose configuration:

```bash
docker-compose up -d
```

This will start:
- Next.js development server on port 3000
- Hot reload for development
- Volume mounts for live code updates

### Development Commands

```bash
# Install dependencies
npm install

# Start development server
npm run dev

# Build for production
npm run build

# Start production server
npm start

# Run linting
npm run lint
```

## Security

### Container Security
- Non-root user execution (UID 1001)
- Minimal base image (Alpine Linux)
- Security headers configured
- Health check endpoints for monitoring

### Network Security
- Network policies restrict ingress/egress traffic
- TLS encryption via cert-manager
- Security headers in application responses

### Application Security
- Security headers (X-Frame-Options, X-Content-Type-Options, Referrer-Policy)
- Non-root container execution
- Minimal attack surface with Alpine Linux

## Monitoring

### Health Checks
- Kubernetes liveness and readiness probes
- Application health endpoints at `/api/health`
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

## Performance

### Build Optimization
- Standalone output reduces image size
- SWC minification for faster builds
- Optimized Docker layers

### Runtime Performance
- Next.js App Router for efficient routing
- Automatic code splitting
- Image optimization
- Font optimization

## Dependencies

### External Services
- Backend API service (Laravel backend recommended)
- Ingress controller for external access

### Internal Components
- Node.js 18 runtime
- Next.js framework
- Tailwind CSS for styling

## Maintenance

### Updates
- Rolling updates supported
- Zero-downtime deployments via ArgoCD
- Automated rollback on failure

### Troubleshooting

### Common Issues
1. **Build Failures**: Check Node.js version and dependencies
2. **API Connection**: Verify backend API URL configuration
3. **Ingress Issues**: Check ingress controller and DNS configuration
4. **Performance**: Monitor resource usage and scaling

### Debug Commands
```bash
# Check pod status
kubectl get pods -n nextjs-frontend

# View logs
kubectl logs -f deployment/nextjs-frontend -n nextjs-frontend

# Check service endpoints
kubectl get svc -n nextjs-frontend

# Test health endpoint
kubectl port-forward svc/nextjs-frontend-service 3000:3000 -n nextjs-frontend
curl http://localhost:3000/api/health
```

## Integration with Backend

The frontend is designed to work with the Laravel backend application. Configure the API URL through the `NEXT_PUBLIC_API_URL` environment variable to point to your backend service.

### API Integration Example
```typescript
// Example API call
const response = await fetch(`${process.env.NEXT_PUBLIC_API_URL}/api/v1/posts`);
const data = await response.json();
```

### Environment Configuration
Update the ConfigMap in the Kubernetes manifests to set the correct API URL for your environment:

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: nextjs-config
data:
  NEXT_PUBLIC_API_URL: "https://your-api-domain.com"
```