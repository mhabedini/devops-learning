# Docker Configurations

This directory contains Docker configurations for all application components.

## Structure

```
docker/
├── laravel/       # Laravel PHP backend
├── nextjs/        # Next.js React frontend
├── redis/         # Redis cache
├── meilisearch/   # Search engine
└── postgres/      # PostgreSQL database
```

## Images

### Laravel
- Based on PHP 8.2-FPM Alpine
- Multi-stage build for optimization
- Includes Nginx and Supervisor
- Health checks configured
- Non-root user execution

### Next.js
- Based on Node.js 18 Alpine
- Multi-stage build for optimization
- Production-optimized build
- Health checks configured
- Non-root user execution

### Redis
- Based on Redis 7 Alpine
- Custom configuration for container environment
- Memory limits and persistence configured
- Health checks enabled

### Meilisearch
- Based on official Meilisearch image
- Lightweight search engine
- Data persistence configured
- Health checks enabled

### PostgreSQL
- Based on PostgreSQL 15 Alpine
- Custom configuration for performance
- Initialization scripts for databases
- Health checks enabled

## Building Images

```bash
# Build all images
docker build -t laravel-backend docker/laravel/
docker build -t nextjs-frontend docker/nextjs/
docker build -t redis-cache docker/redis/
docker build -t meilisearch-engine docker/meilisearch/
docker build -t postgres-db docker/postgres/
```

## Running Locally

```bash
# Start all services
docker-compose up -d

# View logs
docker-compose logs -f

# Stop services
docker-compose down
```