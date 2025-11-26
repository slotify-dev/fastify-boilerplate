FROM oven/bun:latest

# Install postgresql-client and redis for health checks
RUN apt-get update && apt-get install -y \
    postgresql-client \
    redis-tools \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Copy package files
COPY package.json bun.lock ./

# Install dependencies
RUN bun install --ignore-scripts

# Copy source code and migrations
COPY . .

# Copy and set permissions for entrypoint script
COPY docker-entrypoint.sh .
RUN chmod +x docker-entrypoint.sh

# Make sure drizzle migrations are available
RUN mkdir -p drizzle

# Expose port
EXPOSE 3000

# Run the startup script
CMD ["./docker-entrypoint.sh"]

