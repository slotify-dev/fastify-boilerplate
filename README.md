# Node.js Boilerplate

A production-ready Node.js boilerplate built with Fastify, following a modular, layered architecture pattern.

## Prerequisites

Before you begin, ensure you have the following installed:

- [Bun](https://bun.sh/) (latest version) - **Required**: This project uses Bun exclusively. Do not use npm, yarn, or pnpm.
- [Docker](https://www.docker.com/) and [Docker Compose](https://docs.docker.com/compose/) - **Required**: All services (PostgreSQL, Redis) must run via Docker Compose.
- [Git](https://git-scm.com/)

## Development Guide

> **Important**: This project **must** be run using **Bun** and **Docker Compose**. Do not use npm, yarn, pnpm, or install services locally.

### Setup

You have two options for running the application:

#### Option 1: Local Development (Recommended for development)

```bash
# 1. Clone the repository
git clone <repository-url>
cd nodejs-boillerplate

# 2. Install dependencies
bun install

# 3. Copy .env.example to .env and update if needed
cp .env.example .env

# 4. Start only database services (PostgreSQL and Redis)
docker compose up -d postgres redis

# 5. Verify services are running
docker compose ps

# 6. Run database migrations
bun run db:migrate

# 7. Start the development server
bun run dev
```

The server will start on `http://localhost:3000`.

#### Option 2: Full Docker Setup (Recommended for production-like testing)

```bash
# 1. Clone the repository
git clone <repository-url>
cd nodejs-boillerplate

# 2. Start all services including the application
docker compose up -d

# 3. View logs to verify everything started correctly
docker compose logs -f app

# 4. Access the application at http://localhost:3000
```

The application container will automatically:

- Wait for PostgreSQL and Redis to be healthy
- Run database migrations
- Start the server

To rebuild after code changes:

```bash
docker compose up -d --build
```

### Common Commands

```bash
# Application
bun run dev          # Start development server
bun run start        # Start production server

# Code Quality
bun run lint         # Lint code
bun run lint:fix     # Fix linting issues
bun run format       # Format code
bun run quality      # Run all quality checks (TypeScript + lint + format)

# Docker Compose
docker compose up -d postgres redis    # Start only services (database + Redis) for local development
docker compose up -d                   # Run the entire stack (app + database + Redis) in containers
docker compose up                      # Run the entire stack with logs visible
docker compose down                    # Stop all services
docker compose down -v                 # Stop and remove volumes (clean slate)
docker compose logs -f app             # View application logs
docker compose logs -f postgres        # View PostgreSQL logs
docker compose logs -f redis           # View Redis logs
docker compose ps                      # Check service status
docker compose restart app             # Restart only the app container
```

## Project Structure

```
src/
├── server.ts                    # Minimal bootstrap, register plugins & modules
├── app/                         # Fastify-specific server layer
│   ├── plugins/                 # Fastify plugins (auth, redis, swagger, helmet, etc.)
│   ├── hooks/                   # Fastify lifecycle hooks
│   ├── middlewares/             # Any middleware-like adapters
│   ├── schemas/                 # Global JSON schemas
│   ├── routes/                  # Global routes (health, metrics)
│   └── errors/                  # Global error handlers & custom error classes
├── core/                        # Framework-agnostic platform layer
│   ├── config/                  # App config loading (Zod validated)
│   ├── env/                     # Environment schema + validation
│   ├── logger/                  # Pino logger setup
│   ├── utils/                   # Reusable utilities
│   └── security/                # Crypto, hashing, token helpers
├── modules/                     # Feature modules
│   └── <module-name>/
│       ├── domain/              # Pure business logic (entities, types, errors)
│       ├── models/              # Drizzle ORM models/schemas
│       ├── transformers/        # Model to domain entity transformations
│       ├── repository/          # DB operations (Drizzle queries)
│       ├── services/            # Business logic
│       ├── controllers/         # Handlers calling services
│       ├── routes/              # Fastify route definitions
│       ├── schemas/             # Zod validation schemas
│       └── index.ts             # Module entry + register routes
├── libs/                        # Shared wrappers for third-party services (S3, mail, etc.)
└── tests/                       # Test root (unit/integration/e2e)
```

## Tech Stack

| Stack          | What For                  | Why                                                                                        |
| -------------- | ------------------------- | ------------------------------------------------------------------------------------------ |
| Bun            | Runtime & Package Manager | Fast JavaScript runtime with built-in package manager, faster than Node.js for development |
| Fastify        | Web Framework             | High-performance HTTP framework with plugin ecosystem and built-in validation              |
| Drizzle ORM    | Database ORM              | Type-safe SQL ORM with excellent TypeScript support and lightweight footprint              |
| Zod            | Validation                | Runtime type validation and schema definition for requests, responses, and config          |
| Pino           | Logging                   | Fast JSON logger with structured logging and low overhead for production                   |
| Vitest         | Unit Testing              | Fast unit test runner with native ESM support and Vite-powered performance                 |
| Testcontainers | Integration Testing       | Docker-based integration testing for database and service dependencies                     |
| Supertest      | API Testing               | HTTP assertion library for testing Fastify routes and endpoints                            |
| ESLint         | Code Quality              | JavaScript/TypeScript linter for code quality and consistency                              |
| Prettier       | Code Quality              | Opinionated code formatter for consistent code style across the project                    |
| TypeScript     | Code Quality              | Typed JavaScript superset for type safety and better developer experience                  |
| PostgreSQL     | Database                  | Robust relational database with ACID compliance and advanced features                      |
| Redis          | Cache/Queue               | In-memory data store for caching, session storage, and queue management                    |
