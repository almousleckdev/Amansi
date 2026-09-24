import { z } from "zod";

const internationalPhone = z.string().regex(/^\+[1-9]\d{7,14}$/, "Enter a valid phone number in international format");

export const businessProfileSchema = z.object({
  displayName: z.string().trim().min(2, "Display name is required").max(120, "Display name is too long"),
  description: z.string().trim().max(1000, "Description is too long"),
  businessPhoneNumber: internationalPhone,
  businessEmail: z.string().trim().email("Enter a valid email address"),
});

export type BusinessProfileFormValues = z.infer<typeof businessProfileSchema>;

export const locationFormSchema = z.object({
  name: z.string().trim().min(1, "Location name is required"),
  address: z.string().trim().min(3, "Address is required"),
  city: z.string().trim().min(1, "City is required"),
  province: z.string().trim().min(1, "Province is required"),
  latitude: z.number({ message: "Choose the location on the map" }).min(-90).max(90),
  longitude: z.number({ message: "Choose the location on the map" }).min(-180).max(180),
  deliveryRadiusMeters: z.string().trim().regex(/^[1-9]\d*$/, "Enter a delivery radius in metres"),
});

export type LocationFormValues = z.infer<typeof locationFormSchema>;

export const STAFF_INVITE_ROLES = ["STAFF", "MANAGER"] as const;

const newPassword = z.string().min(8, "Password must be at least 8 characters").max(128, "Password is too long");

export const staffInviteSchema = z
  .object({
    phoneNumber: internationalPhone,
    password: newPassword,
    confirmPassword: z.string(),
    role: z.enum(STAFF_INVITE_ROLES),
  })
  .refine((values) => values.password === values.confirmPassword, {
    path: ["confirmPassword"],
    message: "Passwords do not match",
  });

export const staffPasswordResetSchema = z
  .object({ password: newPassword, confirmPassword: z.string() })
  .refine((values) => values.password === values.confirmPassword, {
    path: ["confirmPassword"],
    message: "Passwords do not match",
  });

export type StaffPasswordResetFormValues = z.infer<typeof staffPasswordResetSchema>;

export type StaffInviteFormValues = z.infer<typeof staffInviteSchema>;
