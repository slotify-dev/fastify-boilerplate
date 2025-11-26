import { defineConfig } from "drizzle-kit";

// Drizzle Kit runs in a different context, so we use process.env directly
// Make sure DATABASE_URL is set in your environment or .env file
export default defineConfig({
  schema: "./src/modules/*/models/*.model.ts",
  out: "./drizzle",
  dialect: "postgresql",
  dbCredentials: {
    url: process.env.DATABASE_URL || "postgresql://postgres:postgres@localhost:5432/nodejs_db",
  },
});
