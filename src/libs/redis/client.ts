import Redis from "ioredis";
import { getEnv } from "../../core/env/index.js";
import { getLogger } from "../../core/logger/index.js";

let redisInstance: Redis | null = null;

export function createRedisClient(): Redis {
  if (redisInstance) {
    return redisInstance;
  }

  const env = getEnv();
  const logger = getLogger();

  logger.info({ redisUrl: env.REDIS_URL.replace(/:[^:@]+@/, ":****@") }, "Connecting to Redis");

  redisInstance = new Redis(env.REDIS_URL, {
    maxRetriesPerRequest: 3,
    retryStrategy: (times) => {
      const delay = Math.min(times * 50, 2000);
      return delay;
    },
    reconnectOnError: (err) => {
      const targetError = "READONLY";
      if (err.message.includes(targetError)) {
        return true;
      }
      return false;
    },
  });

  redisInstance.on("connect", () => {
    logger.info("Redis connection established");
  });

  redisInstance.on("error", (err) => {
    logger.error({ err }, "Redis connection error");
  });

  redisInstance.on("close", () => {
    logger.warn("Redis connection closed");
  });

  return redisInstance;
}

export function getRedisClient(): Redis {
  if (!redisInstance) {
    return createRedisClient();
  }
  return redisInstance;
}

export async function closeRedisClient() {
  const logger = getLogger();
  if (redisInstance) {
    await redisInstance.quit();
    logger.info("Redis connection closed");
    redisInstance = null;
  }
}
