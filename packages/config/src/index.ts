import { z, type ZodTypeAny } from "zod";

export class EnvValidationError extends Error {
  constructor(public readonly issues: string[]) {
    super(`Missing or invalid environment configuration:\n${issues.join("\n")}`);
    this.name = "EnvValidationError";
  }
}

export function loadEnv<Schema extends ZodTypeAny>(
  schema: Schema,
  source: Record<string, string | undefined> = process.env,
): z.infer<Schema> {
  const result = schema.safeParse(source);
  if (!result.success) {
    const issues = result.error.issues.map((issue) => `${issue.path.join(".")}: ${issue.message}`);
    throw new EnvValidationError(issues);
  }
  return result.data;
}
