import { z } from "zod";
import { changePasswordSchema } from "./account-schemas";

export type ChangePasswordFormValues = z.infer<typeof changePasswordSchema>;
