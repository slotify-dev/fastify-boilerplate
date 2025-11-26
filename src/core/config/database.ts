import { drizzle } from "drizzle-orm/postgres-js";
import postgres from "postgres";
import { getEnv } from "../env/index.js";
import { getLogger } from "../logger/index.js";

let dbInstance: ReturnType<typeof drizzle> | null = null;
let sqlInstance: ReturnType<typeof postgres> | null = null;

export function createDatabase() {
  if (dbInstance && sqlInstance) {
    return { db: dbInstance, sql: sqlInstance };
  }

  const env = getEnv();
  const logger = getLogger();

  logger.info(
    { databaseUrl: env.DATABASE_URL.replace(/:[^:@]+@/, ":****@") },
    "Connecting to database"
  );

  sqlInstance = postgres(env.DATABASE_URL, {
    max: 10,
    idle_timeout: 20,
    connect_timeout: 10,
  });

  dbInstance = drizzle(sqlInstance);

  logger.info("Database connection established");

  return { db: dbInstance, sql: sqlInstance };
}

export function getDatabase() {
  if (!dbInstance || !sqlInstance) {
    return createDatabase();
  }
  return { db: dbInstance, sql: sqlInstance };
}

export async function closeDatabase() {
  const logger = getLogger();
  if (sqlInstance) {
    await sqlInstance.end();
    logger.info("Database connection closed");
    sqlInstance = null;
    dbInstance = null;
  }
}
