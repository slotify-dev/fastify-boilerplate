#!/bin/bash

# Cursor command to create a new module following the architecture
# Usage: Run from Cursor command palette or execute: ./create-module.sh <module-name>

set -e

MODULE_NAME="$1"

if [ -z "$MODULE_NAME" ]; then
  echo "Error: Module name is required"
  echo "Usage: ./create-module.sh <module-name>"
  exit 1
fi

# Convert to kebab-case if needed
MODULE_NAME=$(echo "$MODULE_NAME" | sed 's/[A-Z]/-\L&/g' | sed 's/^-//')
MODULE_DIR="src/modules/$MODULE_NAME"
# Convert to PascalCase: uppercase first letter and letters after hyphens
# Split by hyphens, uppercase first letter of each word, join together
MODULE_PASCAL=$(echo "$MODULE_NAME" | awk -F'-' '{for(i=1;i<=NF;i++) $i=toupper(substr($i,1,1)) substr($i,2)} 1' OFS='')

echo "Creating module: $MODULE_NAME"
echo "Module directory: $MODULE_DIR"

# Create directory structure
mkdir -p "$MODULE_DIR/domain"
mkdir -p "$MODULE_DIR/models"
mkdir -p "$MODULE_DIR/transformers"
mkdir -p "$MODULE_DIR/repository"
mkdir -p "$MODULE_DIR/services"
mkdir -p "$MODULE_DIR/controllers"
mkdir -p "$MODULE_DIR/routes"
mkdir -p "$MODULE_DIR/schemas"

# Create domain files
cat > "$MODULE_DIR/domain/${MODULE_NAME}.types.ts" << EOF
// Domain types for ${MODULE_NAME} module
// Pure TypeScript types - no framework dependencies

export type ${MODULE_PASCAL}Id = string;

export interface ${MODULE_PASCAL} {
  id: ${MODULE_PASCAL}Id;
  createdAt: Date;
  updatedAt: Date;
}

EOF

cat > "$MODULE_DIR/domain/${MODULE_NAME}.entity.ts" << EOF
// Domain entities for ${MODULE_NAME} module
// Pure business logic entities - no framework dependencies

import type { ${MODULE_PASCAL} } from "@modules/${MODULE_NAME}/domain/${MODULE_NAME}.types.js";

export class ${MODULE_PASCAL}Entity implements ${MODULE_PASCAL} {
  constructor(
    public readonly id: string,
    public readonly createdAt: Date,
    public readonly updatedAt: Date
  ) {}
}

EOF

cat > "$MODULE_DIR/domain/${MODULE_NAME}.errors.ts" << EOF
// Domain-specific errors for ${MODULE_NAME} module
// Pure error classes - no framework dependencies

export class ${MODULE_PASCAL}NotFoundError extends Error {
  constructor(id: string) {
    super(\`${MODULE_PASCAL} with id \${id} not found\`);
    this.name = "${MODULE_PASCAL}NotFoundError";
  }
}

export class ${MODULE_PASCAL}ValidationError extends Error {
  constructor(message: string) {
    super(message);
    this.name = "${MODULE_PASCAL}ValidationError";
  }
}

EOF

cat > "$MODULE_DIR/domain/index.ts" << EOF
export * from "./${MODULE_NAME}.types.js";
export * from "./${MODULE_NAME}.entity.js";
export * from "./${MODULE_NAME}.errors.js";
EOF

# Create models file
cat > "$MODULE_DIR/models/${MODULE_NAME}.model.ts" << EOF
// Drizzle ORM models for ${MODULE_NAME} module
import { pgTable, timestamp, uuid } from "drizzle-orm/pg-core";

export const ${MODULE_NAME}Table = pgTable("${MODULE_NAME}", {
  id: uuid("id").primaryKey().defaultRandom(),
  createdAt: timestamp("created_at").notNull().defaultNow(),
  updatedAt: timestamp("updated_at").notNull().defaultNow(),
});

export type ${MODULE_PASCAL}Model = typeof ${MODULE_NAME}Table.\$inferSelect;
export type New${MODULE_PASCAL}Model = typeof ${MODULE_NAME}Table.\$inferInsert;
EOF

cat > "$MODULE_DIR/models/index.ts" << EOF
export * from "./${MODULE_NAME}.model.js";
EOF

# Create transformers file
cat > "$MODULE_DIR/transformers/${MODULE_NAME}.transformer.ts" << EOF
// Transformers for ${MODULE_NAME} module - Convert between database models and domain entities
// Framework-agnostic transformation logic

import type { ${MODULE_PASCAL} } from "@modules/${MODULE_NAME}/domain/${MODULE_NAME}.types.js";
import type { ${MODULE_PASCAL}Model } from "@modules/${MODULE_NAME}/models/${MODULE_NAME}.model.js";

/**
 * Transforms a database model to a domain entity
 * @param model - The database model from Drizzle ORM
 * @returns The domain entity
 */
export function toDomainEntity(model: ${MODULE_PASCAL}Model): ${MODULE_PASCAL} {
  return {
    id: model.id,
    createdAt: model.createdAt,
    updatedAt: model.updatedAt,
  };
}

/**
 * Transforms multiple database models to domain entities
 * @param models - Array of database models from Drizzle ORM
 * @returns Array of domain entities
 */
export function toDomainEntities(models: ${MODULE_PASCAL}Model[]): ${MODULE_PASCAL}[] {
  return models.map(toDomainEntity);
}
EOF

cat > "$MODULE_DIR/transformers/index.ts" << EOF
export * from "./${MODULE_NAME}.transformer.js";
EOF

# Create repository file
cat > "$MODULE_DIR/repository/${MODULE_NAME}.repo.ts" << EOF
// Repository for ${MODULE_NAME} module - Database operations using Drizzle ORM
import { eq } from "drizzle-orm";
import { getDatabase } from "@core/config/index.js";
import { getLogger } from "@core/logger/index.js";
import { ${MODULE_NAME}Table, type New${MODULE_PASCAL}Model, type ${MODULE_PASCAL}Model } from "@modules/${MODULE_NAME}/models/${MODULE_NAME}.model.js";

const logger = getLogger();

export async function find${MODULE_PASCAL}ById(id: string): Promise<${MODULE_PASCAL}Model | null> {
  const { db } = getDatabase();
  
  const result = await db
    .select()
    .from(${MODULE_NAME}Table)
    .where(eq(${MODULE_NAME}Table.id, id))
    .limit(1);

  if (result.length === 0 || !result[0]) {
    return null;
  }

  return result[0];
}

export async function create${MODULE_PASCAL}(data: New${MODULE_PASCAL}Model): Promise<${MODULE_PASCAL}Model> {
  const { db } = getDatabase();
  
  logger.info({ data }, "Creating ${MODULE_NAME}");

  const [result] = await db
    .insert(${MODULE_NAME}Table)
    .values(data)
    .returning();

  if (!result) {
    throw new Error("Failed to create ${MODULE_NAME}");
  }

  return result;
}

export async function findAll${MODULE_PASCAL}s(): Promise<${MODULE_PASCAL}Model[]> {
  const { db } = getDatabase();
  
  const results = await db.select().from(${MODULE_NAME}Table);

  return results;
}

export async function update${MODULE_PASCAL}(
  id: string,
  data: Partial<New${MODULE_PASCAL}Model>
): Promise<${MODULE_PASCAL}Model | null> {
  const { db } = getDatabase();
  
  logger.info({ id, data }, "Updating ${MODULE_NAME}");

  const [result] = await db
    .update(${MODULE_NAME}Table)
    .set({ ...data, updatedAt: new Date() })
    .where(eq(${MODULE_NAME}Table.id, id))
    .returning();

  if (!result) {
    return null;
  }

  return result;
}

export async function delete${MODULE_PASCAL}(id: string): Promise<boolean> {
  const { db } = getDatabase();
  
  logger.info({ id }, "Deleting ${MODULE_NAME}");

  const result = await db
    .delete(${MODULE_NAME}Table)
    .where(eq(${MODULE_NAME}Table.id, id))
    .returning();

  return result.length > 0;
}
EOF

cat > "$MODULE_DIR/repository/index.ts" << EOF
export * from "./${MODULE_NAME}.repo.js";
EOF

# Create services file
cat > "$MODULE_DIR/services/${MODULE_NAME}.service.ts" << EOF
// Service layer for ${MODULE_NAME} module - Business logic
import { getLogger } from "@core/logger/index.js";
import type { ${MODULE_PASCAL} } from "@modules/${MODULE_NAME}/domain/${MODULE_NAME}.types.js";
import { ${MODULE_PASCAL}NotFoundError, ${MODULE_PASCAL}ValidationError } from "@modules/${MODULE_NAME}/domain/${MODULE_NAME}.errors.js";
import * as ${MODULE_NAME}Repo from "@modules/${MODULE_NAME}/repository/${MODULE_NAME}.repo.js";
import { toDomainEntity, toDomainEntities } from "@modules/${MODULE_NAME}/transformers/${MODULE_NAME}.transformer.js";

const logger = getLogger();

export async function get${MODULE_PASCAL}ById(id: string): Promise<${MODULE_PASCAL}> {
  logger.info({ id }, "Getting ${MODULE_NAME} by id");

  const model = await ${MODULE_NAME}Repo.find${MODULE_PASCAL}ById(id);

  if (!model) {
    throw new ${MODULE_PASCAL}NotFoundError(id);
  }

  return toDomainEntity(model);
}

export async function create${MODULE_PASCAL}(data: { [key: string]: unknown }): Promise<${MODULE_PASCAL}> {
  logger.info({ data }, "Creating ${MODULE_NAME}");

  // Add validation logic here
  if (!data) {
    throw new ${MODULE_PASCAL}ValidationError("Invalid ${MODULE_NAME} data");
  }

  const model = await ${MODULE_NAME}Repo.create${MODULE_PASCAL}(data as Parameters<typeof ${MODULE_NAME}Repo.create${MODULE_PASCAL}>[0]);
  return toDomainEntity(model);
}

export async function getAll${MODULE_PASCAL}s(): Promise<${MODULE_PASCAL}[]> {
  logger.info("Getting all ${MODULE_NAME}s");

  const models = await ${MODULE_NAME}Repo.findAll${MODULE_PASCAL}s();
  return toDomainEntities(models);
}

export async function update${MODULE_PASCAL}(
  id: string,
  data: Partial<{ [key: string]: unknown }>
): Promise<${MODULE_PASCAL}> {
  logger.info({ id, data }, "Updating ${MODULE_NAME}");

  const model = await ${MODULE_NAME}Repo.update${MODULE_PASCAL}(id, data as Parameters<typeof ${MODULE_NAME}Repo.update${MODULE_PASCAL}>[1]);

  if (!model) {
    throw new ${MODULE_PASCAL}NotFoundError(id);
  }

  return toDomainEntity(model);
}

export async function delete${MODULE_PASCAL}(id: string): Promise<void> {
  logger.info({ id }, "Deleting ${MODULE_NAME}");

  const deleted = await ${MODULE_NAME}Repo.delete${MODULE_PASCAL}(id);

  if (!deleted) {
    throw new ${MODULE_PASCAL}NotFoundError(id);
  }
}
EOF

cat > "$MODULE_DIR/services/index.ts" << EOF
export * from "./${MODULE_NAME}.service.js";
EOF

# Create schemas file
cat > "$MODULE_DIR/schemas/${MODULE_NAME}.schema.ts" << EOF
// Zod validation schemas for ${MODULE_NAME} module
import { z } from "zod";

export const create${MODULE_PASCAL}Schema = z.object({
  // Add your validation fields here
});

export const update${MODULE_PASCAL}Schema = z.object({
  // Add your validation fields here
}).partial();

export const ${MODULE_NAME}ParamsSchema = z.object({
  id: z.string().uuid(),
});

export const ${MODULE_NAME}ResponseSchema = z.object({
  id: z.string().uuid(),
  createdAt: z.date(),
  updatedAt: z.date(),
});
EOF

cat > "$MODULE_DIR/schemas/index.ts" << EOF
export * from "./${MODULE_NAME}.schema.js";
EOF

# Create controllers file
cat > "$MODULE_DIR/controllers/${MODULE_NAME}.controller.ts" << EOF
// Controllers for ${MODULE_NAME} module - Request handlers
import type { FastifyRequest, FastifyReply } from "fastify";
import { z } from "zod";
import * as ${MODULE_NAME}Service from "@modules/${MODULE_NAME}/services/${MODULE_NAME}.service.js";
import * as ${MODULE_NAME}Schema from "@modules/${MODULE_NAME}/schemas/${MODULE_NAME}.schema.js";

export async function get${MODULE_PASCAL}ById(
  request: FastifyRequest<{ Params: z.infer<typeof ${MODULE_NAME}Schema.${MODULE_NAME}ParamsSchema> }>,
  reply: FastifyReply
) {
  const { id } = request.params;
  const ${MODULE_NAME} = await ${MODULE_NAME}Service.get${MODULE_PASCAL}ById(id);
  return reply.send(${MODULE_NAME});
}

export async function create${MODULE_PASCAL}(
  request: FastifyRequest<{ Body: z.infer<typeof ${MODULE_NAME}Schema.create${MODULE_PASCAL}Schema> }>,
  reply: FastifyReply
) {
  const body = request.body as z.infer<typeof ${MODULE_NAME}Schema.create${MODULE_PASCAL}Schema>;
  const ${MODULE_NAME} = await ${MODULE_NAME}Service.create${MODULE_PASCAL}(body);
  return reply.code(201).send(${MODULE_NAME});
}

export async function getAll${MODULE_PASCAL}s(
  request: FastifyRequest,
  reply: FastifyReply
) {
  const ${MODULE_NAME}s = await ${MODULE_NAME}Service.getAll${MODULE_PASCAL}s();
  return reply.send(${MODULE_NAME}s);
}

export async function update${MODULE_PASCAL}(
  request: FastifyRequest<{ 
    Params: z.infer<typeof ${MODULE_NAME}Schema.${MODULE_NAME}ParamsSchema>;
    Body: z.infer<typeof ${MODULE_NAME}Schema.update${MODULE_PASCAL}Schema>;
  }>,
  reply: FastifyReply
) {
  const { id } = request.params;
  const body = request.body as z.infer<typeof ${MODULE_NAME}Schema.update${MODULE_PASCAL}Schema>;
  const ${MODULE_NAME} = await ${MODULE_NAME}Service.update${MODULE_PASCAL}(id, body);
  return reply.send(${MODULE_NAME});
}

export async function delete${MODULE_PASCAL}(
  request: FastifyRequest<{ Params: z.infer<typeof ${MODULE_NAME}Schema.${MODULE_NAME}ParamsSchema> }>,
  reply: FastifyReply
) {
  const { id } = request.params;
  await ${MODULE_NAME}Service.delete${MODULE_PASCAL}(id);
  return reply.code(204).send();
}
EOF

cat > "$MODULE_DIR/controllers/index.ts" << EOF
export * from "./${MODULE_NAME}.controller.js";
EOF

# Create routes file
cat > "$MODULE_DIR/routes/${MODULE_NAME}.routes.ts" << EOF
// Routes for ${MODULE_PASCAL} module - Fastify route definitions
import type { FastifyInstance } from "fastify";
import * as ${MODULE_NAME}Controller from "@modules/${MODULE_NAME}/controllers/${MODULE_NAME}.controller.js";
import * as ${MODULE_NAME}Schema from "@modules/${MODULE_NAME}/schemas/${MODULE_NAME}.schema.js";

export async function ${MODULE_NAME}Routes(fastify: FastifyInstance) {
  // GET /${MODULE_NAME}s - Get all ${MODULE_NAME}s
  fastify.get(
    "/${MODULE_NAME}s",
    {
      schema: {
        response: {
          200: {
            type: "array",
            items: ${MODULE_NAME}Schema.${MODULE_NAME}ResponseSchema,
          },
        },
      },
    },
    ${MODULE_NAME}Controller.getAll${MODULE_PASCAL}s
  );

  // GET /${MODULE_NAME}s/:id - Get ${MODULE_NAME} by id
  fastify.get(
    "/${MODULE_NAME}s/:id",
    {
      schema: {
        params: ${MODULE_NAME}Schema.${MODULE_NAME}ParamsSchema,
        response: {
          200: ${MODULE_NAME}Schema.${MODULE_NAME}ResponseSchema,
        },
      },
    },
    ${MODULE_NAME}Controller.get${MODULE_PASCAL}ById
  );

  // POST /${MODULE_NAME}s - Create ${MODULE_NAME}
  fastify.post(
    "/${MODULE_NAME}s",
    {
      schema: {
        body: ${MODULE_NAME}Schema.create${MODULE_PASCAL}Schema,
        response: {
          201: ${MODULE_NAME}Schema.${MODULE_NAME}ResponseSchema,
        },
      },
    },
    ${MODULE_NAME}Controller.create${MODULE_PASCAL}
  );

  // PUT /${MODULE_NAME}s/:id - Update ${MODULE_NAME}
  fastify.put(
    "/${MODULE_NAME}s/:id",
    {
      schema: {
        params: ${MODULE_NAME}Schema.${MODULE_NAME}ParamsSchema,
        body: ${MODULE_NAME}Schema.update${MODULE_PASCAL}Schema,
        response: {
          200: ${MODULE_NAME}Schema.${MODULE_NAME}ResponseSchema,
        },
      },
    },
    ${MODULE_NAME}Controller.update${MODULE_PASCAL}
  );

  // DELETE /${MODULE_NAME}s/:id - Delete ${MODULE_NAME}
  fastify.delete(
    "/${MODULE_NAME}s/:id",
    {
      schema: {
        params: ${MODULE_NAME}Schema.${MODULE_NAME}ParamsSchema,
      },
    },
    ${MODULE_NAME}Controller.delete${MODULE_PASCAL}
  );
}
EOF

cat > "$MODULE_DIR/routes/index.ts" << EOF
export * from "./${MODULE_NAME}.routes.js";
EOF

# Create main index.ts file
cat > "$MODULE_DIR/index.ts" << EOF
// Module entry point - Registers routes as Fastify plugin
import type { FastifyInstance } from "fastify";
import { ${MODULE_NAME}Routes } from "@modules/${MODULE_NAME}/routes/${MODULE_NAME}.routes.js";

export default async function ${MODULE_NAME}Module(fastify: FastifyInstance) {
  await fastify.register(${MODULE_NAME}Routes);
}
EOF

echo ""
echo "✅ Module '$MODULE_NAME' created successfully!"
echo ""
echo "Next steps:"
echo "1. Update the schemas in: $MODULE_DIR/schemas/${MODULE_NAME}.schema.ts"
echo "2. Update the model in: $MODULE_DIR/models/${MODULE_NAME}.model.ts"
echo "3. Register the module in src/server.ts:"
echo "   await fastify.register(import('./modules/$MODULE_NAME/index.js').then(m => m.default));"
echo "4. Run database migrations: bun run db:generate"
echo ""

