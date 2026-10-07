import { z } from "zod";
import { registrationSchema } from "./registration-schema";

export type RegistrationFormValues = z.infer<typeof registrationSchema>;
