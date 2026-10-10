import { z } from "zod";
import type { ApplicationCopy } from "@/lib/i18n/application-copy";
import { VEHICLE_TYPES } from "./vehicle-types";

export function createRiderVehicleSchema(messages: ApplicationCopy["validation"]) {
  return z
    .object({
      nationalIdNumber: z.string({ message: messages.required }).trim().min(1, messages.required),
      vehicleType: z.enum(VEHICLE_TYPES, { message: messages.required }),
      vehiclePlateNumber: z.string().trim().optional(),
      vehicleColor: z.string().trim().optional(),
    })
    .superRefine((values, context) => {
      if (values.vehicleType === "BICYCLE") return;
      if (!values.vehiclePlateNumber) context.addIssue({ code: "custom", path: ["vehiclePlateNumber"], message: messages.required });
      if (!values.vehicleColor) context.addIssue({ code: "custom", path: ["vehicleColor"], message: messages.required });
    });
}
