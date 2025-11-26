import Fastify from "fastify";
import { loadEnv } from "./core/env/index.js";
import { createLogger } from "./core/logger/index.js";
import { createDatabase, closeDatabase } from "./core/config/index.js";
import { createRedisClient, closeRedisClient } from "./libs/redis/index.js";

export async function buildServer() {
  const env = loadEnv();

  const fastify = Fastify({
    logger: {
      level: env.LOG_LEVEL,
      transport:
        env.NODE_ENV === "development"
          ? {
              target: "pino-pretty",
              options: {
                colorize: true,
                translateTime: "HH:MM:ss Z",
                ignore: "pid,hostname",
              },
            }
          : undefined,
    },
    disableRequestLogging: env.NODE_ENV === "production",
  });

  // Initialize database
  createDatabase();

  // Initialize Redis
  createRedisClient();

  // Error handler
  fastify.setErrorHandler((error, request, reply) => {
    fastify.log.error({ err: error, reqId: request.id }, "Request error");

    // Handle validation errors
    if (error.name === "ValidationError") {
      return reply.status(400).send({
        statusCode: 400,
        error: "Bad Request",
        message: error.message,
      });
    }

    // Handle not found errors
    if (error.message?.includes("NotFound")) {
      return reply.status(404).send({
        statusCode: 404,
        error: "Not Found",
        message: error.message,
      });
    }

    // Default error response
    return reply.status(error.statusCode || 500).send({
      statusCode: error.statusCode || 500,
      error: error.name || "Internal Server Error",
      message: error.message || "An unexpected error occurred",
    });
  });

  // Register modules
  const workFeedbackModule = await import("@modules/work-feedback/index.js");
  await fastify.register(workFeedbackModule.default);

  // Health check route
  fastify.get("/health", async () => {
    return { status: "ok", timestamp: new Date().toISOString() };
  });

  return fastify;
}

async function start() {
  try {
    const env = loadEnv();
    const server = await buildServer();

    await server.listen({ port: env.PORT, host: "0.0.0.0" });

    const logger = createLogger();
    logger.info({ port: env.PORT }, "Server started successfully");
  } catch (err) {
    const logger = createLogger();
    logger.error({ err }, "Error starting server");
    process.exit(1);
  }
}

// Graceful shutdown
process.on("SIGTERM", async () => {
  const logger = createLogger();
  logger.info("SIGTERM received, shutting down gracefully");

  await closeDatabase();
  await closeRedisClient();

  process.exit(0);
});

process.on("SIGINT", async () => {
  const logger = createLogger();
  logger.info("SIGINT received, shutting down gracefully");

  await closeDatabase();
  await closeRedisClient();

  process.exit(0);
});

start();
