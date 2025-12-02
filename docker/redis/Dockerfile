# Redis Dockerfile
# Based on official Redis image with custom configuration

FROM redis:7-alpine

# Install additional tools
RUN apk add --no-cache curl

# Create custom Redis configuration
COPY docker/redis/redis.conf /usr/local/etc/redis/redis.conf

# Create data directory
RUN mkdir -p /data && chown redis:redis /data

# Switch to non-root user
USER redis

# Expose Redis port
EXPOSE 6379

# Volume for data persistence
VOLUME ["/data"]

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD redis-cli ping || exit 1

# Start Redis with custom configuration
CMD ["redis-server", "/usr/local/etc/redis/redis.conf"]