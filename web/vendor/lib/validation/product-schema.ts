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
    choice: z.enum(["ONE", "MANY"]),
    required: z.boolean(),
    minChoices: z.string().trim().regex(/^\d+$/, "Enter a whole number"),
    maxChoices: z.string().trim().regex(/^\d+$/, "Enter a whole number"),
    options: z
      .array(z.object({ name: z.string().trim().min(1, "Option name is required"), priceDelta: wholeAmount }))
      .min(1, "Add at least one option"),
  })
  .superRefine((values, context) => {
    if (values.choice === "ONE") {
      return;
    }
    const min = Number(values.minChoices);
    const max = Number(values.maxChoices);
    if (max < 2) {
      context.addIssue({ code: "custom", path: ["maxChoices"], message: "Allow at least 2 choices, or switch to “Only one”" });
    }
    if (values.required && min > max) {
      context.addIssue({ code: "custom", path: ["minChoices"], message: "“At least” cannot be more than “At most”" });
    }
    if (max > values.options.length) {
      context.addIssue({ code: "custom", path: ["maxChoices"], message: "More choices than options added" });
    }
  });

export type OptionGroupFormValues = z.infer<typeof optionGroupSchema>;
