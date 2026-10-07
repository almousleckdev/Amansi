import { z } from "zod";
import { staffPasswordResetSchema } from "./restaurant-schemas";

export type StaffPasswordResetFormValues = z.infer<typeof staffPasswordResetSchema>;
