import { z } from "zod";

const vendorEnvSchema = z.object({
  NEXT_PUBLIC_API_BASE_URL: z.string().url(),
  NODE_ENV: z.enum(["development", "test", "production"]),
});

export const env = vendorEnvSchema.parse(process.env);
