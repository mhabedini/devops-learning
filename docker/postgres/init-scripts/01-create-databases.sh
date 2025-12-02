#!/bin/bash
# PostgreSQL initialization script
# This script runs when the database is first created

set -e

# Create additional databases if needed
psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<-EOSQL
    CREATE DATABASE laravel;
    CREATE DATABASE nextjs;
    CREATE DATABASE keycloak;
    
    -- Create users for each application
    CREATE USER laravel WITH PASSWORD 'laravel_password';
    CREATE USER nextjs WITH PASSWORD 'nextjs_password';
    CREATE USER keycloak WITH PASSWORD 'keycloak_password';
    
    -- Grant privileges
    GRANT ALL PRIVILEGES ON DATABASE laravel TO laravel;
    GRANT ALL PRIVILEGES ON DATABASE nextjs TO nextjs;
    GRANT ALL PRIVILEGES ON DATABASE keycloak TO keycloak;
    
    -- Create extensions
    \c laravel;
    CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
    CREATE EXTENSION IF NOT EXISTS "pg_stat_statements";
    
    \c nextjs;
    CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
    CREATE EXTENSION IF NOT EXISTS "pg_stat_statements";
EOSQL

echo "Database initialization completed"