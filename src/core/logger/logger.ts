import pino from "pino";
import { getEnv } from "../env";

let loggerInstance: pino.Logger | null = null;

export function createLogger(): pino.Logger {
  if (loggerInstance) {
    return loggerInstance;
  }

  const env = getEnv();
  const isDevelopment = env.NODE_ENV === "development";

  loggerInstance = pino({
    level: env.LOG_LEVEL,
    transport: isDevelopment
      ? {
          target: "pino-pretty",
          options: {
            colorize: true,
            translateTime: "HH:MM:ss Z",
            ignore: "pid,hostname",
          },
        }
      : undefined,
  });

  return loggerInstance;
}

export function getLogger(): pino.Logger {
  if (!loggerInstance) {
    return createLogger();
  }
  return loggerInstance;
}
