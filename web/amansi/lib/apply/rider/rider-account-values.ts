import type { z } from "zod";
import type { createRiderAccountSchema } from "./rider-account-schema";

export type RiderAccountValues = z.infer<ReturnType<typeof createRiderAccountSchema>>;
