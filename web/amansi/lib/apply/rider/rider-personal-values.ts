import type { z } from "zod";
import type { createRiderPersonalSchema } from "./rider-personal-schema";

export type RiderPersonalValues = z.infer<ReturnType<typeof createRiderPersonalSchema>>;
