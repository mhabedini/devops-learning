# Meilisearch Dockerfile
# Lightweight search engine container

FROM getmeili/meilisearch:v1.5

# Create data directory
RUN mkdir -p /meili_data && chown -R meili:meili /meili_data

# Switch to non-root user
USER meili

# Expose Meilisearch port
EXPOSE 7700

# Volume for data persistence
VOLUME ["/meili_data"]

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD curl -f http://localhost:7700/health || exit 1

# Start Meilisearch
CMD ["meilisearch", "--db-path", "/meili_data", "--http-addr", "0.0.0.0:7700"]