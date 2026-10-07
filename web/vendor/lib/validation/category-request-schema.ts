import { z } from "zod";

export const CATEGORY_REQUEST_KINDS = ["PRODUCT", "BUSINESS"] as const;

export const categoryRequestSchema = z.object({
  kind: z.enum(CATEGORY_REQUEST_KINDS),
  name: z.string().trim().min(1, "Category name is required").max(80, "Category name is too long"),
});

export type CategoryRequestFormValues = z.infer<typeof categoryRequestSchema>;
