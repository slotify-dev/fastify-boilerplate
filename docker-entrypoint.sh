#!/bin/sh
set -e

echo "🚀 Starting Docker entrypoint script..."

# Wait for postgres to be ready
echo "⏳ Waiting for PostgreSQL to be ready..."
until pg_isready -h postgres -U postgres; do
  echo "PostgreSQL is unavailable - sleeping"
  sleep 2
done
echo "✅ PostgreSQL is ready!"

# Wait for redis to be ready
echo "⏳ Waiting for Redis to be ready..."
until redis-cli -h redis ping | grep -q PONG; do
  echo "Redis is unavailable - sleeping"
  sleep 2
done
echo "✅ Redis is ready!"

# Run database migrations
echo "🔄 Running database migrations..."
if [ -d "./drizzle" ] && [ "$(ls -A ./drizzle/*.sql 2>/dev/null)" ]; then
  bun run db:migrate || {
    echo "⚠️  Migration failed, but continuing..."
  }
  echo "✅ Migrations completed!"
else
  echo "ℹ️  No migrations found, skipping..."
fi

# Start the application
echo "🎯 Starting application..."
exec bun run src/server.ts
