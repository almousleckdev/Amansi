import { z } from "zod";
import { phoneRequestSchema } from "./auth-schema";

export type PhoneRequestValues = z.infer<typeof phoneRequestSchema>;
