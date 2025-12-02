# PostgreSQL Dockerfile
# Custom PostgreSQL image with additional tools

FROM postgres:15-alpine

# Install additional tools
RUN apk add --no-cache \
    curl \
    postgresql-contrib \
    postgresql-client

# Create custom configuration directory
RUN mkdir -p /etc/postgresql && chown postgres:postgres /etc/postgresql

# Copy custom configuration
COPY docker/postgres/postgresql.conf /etc/postgresql/postgresql.conf
COPY docker/postgres/init-scripts/ /docker-entrypoint-initdb.d/

# Switch to postgres user
USER postgres

# Expose PostgreSQL port
EXPOSE 5432

# Volume for data persistence
VOLUME ["/var/lib/postgresql/data"]

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=30s --retries=3 \
  CMD pg_isready -U postgres -d postgres || exit 1

# Start PostgreSQL with custom configuration
CMD ["postgres", "-c", "config_file=/etc/postgresql/postgresql.conf"]