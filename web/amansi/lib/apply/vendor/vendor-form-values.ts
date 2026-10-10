import type { z } from "zod";
import type { createVendorRegistrationSchema } from "./vendor-registration-schema";

export type VendorFormValues = z.infer<ReturnType<typeof createVendorRegistrationSchema>>;
