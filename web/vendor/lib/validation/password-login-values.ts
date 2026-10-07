import { z } from "zod";
import { passwordLoginSchema } from "./auth-schema";

export type PasswordLoginValues = z.infer<typeof passwordLoginSchema>;
