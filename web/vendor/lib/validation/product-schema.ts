import { z } from "zod";

const wholeAmount = z.string().trim().regex(/^\d+$/, "Enter a whole amount in FCFA");

export const productSchema = z.object({
  name: z.string().trim().min(1, "Product name is required").max(120, "Product name is too long"),
  description: z.string().trim().max(1000, "Description is too long"),
  categoryId: z.string().min(1, "Choose a category"),
  price: wholeAmount,
});

export type ProductFormValues = z.infer<typeof productSchema>;

export const optionGroupSchema = z
  .object({
    name: z.string().trim().min(1, "Group name is required").max(80, "Group name is too long"),
    required: z.boolean(),
    minSelections: z.string().trim().regex(/^\d+$/, "Enter a whole number"),
    maxSelections: z.string().trim().regex(/^\d+$/, "Enter a whole number"),
    options: z
      .array(z.object({ name: z.string().trim().min(1, "Option name is required"), priceDelta: wholeAmount }))
      .min(1, "Add at least one option"),
  })
  .superRefine((values, context) => {
    const min = Number(values.minSelections);
    const max = Number(values.maxSelections);
    if (Number.isFinite(min) && Number.isFinite(max) && min > max) {
      context.addIssue({ code: "custom", path: ["maxSelections"], message: "Maximum must be at least the minimum" });
    }
    if (values.required && Number.isFinite(max) && max < 1) {
      context.addIssue({ code: "custom", path: ["maxSelections"], message: "A required group needs a maximum of at least 1" });
    }
  });

export type OptionGroupFormValues = z.infer<typeof optionGroupSchema>;
