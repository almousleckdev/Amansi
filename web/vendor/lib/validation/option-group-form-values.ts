import { z } from "zod";
import { optionGroupSchema } from "./product-schema";

export type OptionGroupFormValues = z.infer<typeof optionGroupSchema>;
