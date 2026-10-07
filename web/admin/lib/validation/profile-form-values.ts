import { z } from "zod";
import { profileSchema } from "./account-schemas";

export type ProfileFormValues = z.infer<typeof profileSchema>;
