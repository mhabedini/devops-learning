# Meilisearch GitOps Application

This directory contains the ArgoCD application configuration for deploying Meilisearch, a powerful, fast, and easy-to-use search engine.

## Overview

Meilisearch is deployed using the official Helm chart with production-ready configurations optimized for local development and testing environments.

## Features

- **High Performance**: Lightning-fast search with typo tolerance
- **Easy to Use**: Simple RESTful API
- **Production Ready**: Configured with proper resource limits, health checks, and security contexts
- **Persistent Storage**: Uses local-path storage class for data persistence
- **TLS Enabled**: Automatic SSL certificate management via cert-manager
- **Ingress**: Configured with NGINX ingress controller

## Configuration

### Key Settings

- **Image**: `getmeili/meilisearch:v1.6.0`
- **Service Port**: 7700
- **Storage**: 10Gi persistent volume
- **Resources**: 
  - Requests: 256Mi memory, 100m CPU
  - Limits: 512Mi memory, 500m CPU

### Environment Variables

- `MEILI_ENV`: Set to `production`
- `MEILI_NO_ANALYTICS`: Disabled for privacy
- `MEILI_LOG_LEVEL`: Set to `info`
- `MEILI_MAX_INDEXING_MEMORY`: Limited to 256Mb
- `MEILI_HTTP_PAYLOAD_SIZE_LIMIT`: Set to 100mb for large documents

### Security

- Runs as non-root user (UID 1000)
- Read-only root filesystem
- Dropped all capabilities
- Resource limits enforced

## Access

Once deployed, Meilisearch will be accessible at:
- **HTTP**: `http://search.local.dev`
- **HTTPS**: `https://search.local.dev` (automatic SSL)

## Usage

### Creating an Index

```bash
curl -X POST 'https://search.local.dev/indexes' \
  -H 'Content-Type: application/json' \
  -H 'Authorization: Bearer YOUR_MASTER_KEY' \
  -d '{ "uid": "movies", "primaryKey": "id" }'
```

### Adding Documents

```bash
curl -X POST 'https://search.local.dev/indexes/movies/documents' \
  -H 'Content-Type: application/json' \
  -H 'Authorization: Bearer YOUR_MASTER_KEY' \
  -d '[
    { "id": 1, "title": "The Shawshank Redemption", "genre": "Drama" },
    { "id": 2, "title": "The Godfather", "genre": "Crime" }
  ]'
```

### Searching

```bash
curl 'https://search.local.dev/indexes/movies/search?q=godfather'
```

## Master Key

⚠️ **Important**: You must create a secret with the master key before deploying:

```bash
kubectl create secret generic meilisearch-secret \
  --from-literal=master-key='your-secure-master-key-here' \
  -n meilisearch
```

## Monitoring

The application includes:
- Liveness probe: `/health` endpoint
- Readiness probe: `/health` endpoint
- Resource usage monitoring
- Pod restart policies

## Troubleshooting

### Check Pod Status
```bash
kubectl get pods -n meilisearch
```

### View Logs
```bash
kubectl logs -f deployment/meilisearch -n meilisearch
```

### Check Ingress
```bash
kubectl get ingress -n meilisearch
```

### Verify Storage
```bash
kubectl get pvc -n meilisearch
```

## Updates

To update Meilisearch:
1. Update the image tag in `application.yaml`
2. Commit and push changes
3. ArgoCD will automatically sync the changes

## More Information

- [Meilisearch Documentation](https://docs.meilisearch.com/)
- [Meilisearch Kubernetes Helm Chart](https://github.com/meilisearch/meilisearch-kubernetes)
- [Meilisearch API Reference](https://docs.meilisearch.com/reference/api/)