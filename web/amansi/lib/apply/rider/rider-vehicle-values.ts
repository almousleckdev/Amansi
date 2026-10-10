import type { z } from "zod";
import type { createRiderVehicleSchema } from "./rider-vehicle-schema";

export type RiderVehicleValues = z.infer<ReturnType<typeof createRiderVehicleSchema>>;
