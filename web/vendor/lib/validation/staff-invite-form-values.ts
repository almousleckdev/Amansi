import { z } from "zod";
import { staffInviteSchema } from "./restaurant-schemas";

export type StaffInviteFormValues = z.infer<typeof staffInviteSchema>;
