import { envSchema, type Env } from "./env.schema.js";

let env: Env | null = null;

export function loadEnv(): Env {
  if (env) {
    return env;
  }

  const rawEnv = {
    PORT: process.env.PORT,
    NODE_ENV: process.env.NODE_ENV,
    REDIS_URL: process.env.REDIS_URL,
    LOG_LEVEL: process.env.LOG_LEVEL,
    DATABASE_URL: process.env.DATABASE_URL,
  };

  env = envSchema.parse(rawEnv);
  return env;
}

export function getEnv(): Env {
  if (!env) {
    return loadEnv();
  }
  return env;
}
