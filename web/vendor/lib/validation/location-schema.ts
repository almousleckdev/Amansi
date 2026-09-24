import { z } from "zod";
import { DAYS_OF_WEEK } from "./registration-schema";

export const createLocationSchema = z.object({
  name: z.string().min(1, "Location name is required"),
  address: z.string().min(3, "Address is required"),
  city: z.string().min(1, "City is required"),
  province: z.string().min(1, "Province is required"),
  latitude: z.number().min(-90).max(90),
  longitude: z.number().min(-180).max(180),
  deliveryRadiusMeters: z.number().int().positive("Delivery radius must be greater than zero"),
  openingHours: z
    .array(
      z.object({
        dayOfWeek: z.enum(DAYS_OF_WEEK),
        opensAt: z.string().regex(/^\d{2}:\d{2}$/),
        closesAt: z.string().regex(/^\d{2}:\d{2}$/),
      }),
    )
    .min(1, "Select at least one opening day"),
});

export type CreateLocationValues = z.infer<typeof createLocationSchema>;
