import { z } from "zod";
import { productSchema } from "./product-schema";

export type ProductFormValues = z.infer<typeof productSchema>;
