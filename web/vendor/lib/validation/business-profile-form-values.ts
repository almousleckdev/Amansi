import { z } from "zod";
import { businessProfileSchema } from "./restaurant-schemas";

export type BusinessProfileFormValues = z.infer<typeof businessProfileSchema>;
