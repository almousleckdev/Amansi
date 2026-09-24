import { z } from "zod";

const MAX_FILE_SIZE_BYTES = 10 * 1024 * 1024;
const ACCEPTED_DOCUMENT_TYPES = ["application/pdf", "image/jpeg", "image/png"];

const requiredFile = z
  .instanceof(File, { message: "This document is required" })
  .refine((file) => file.size > 0, "This document is required")
  .refine((file) => file.size <= MAX_FILE_SIZE_BYTES, "File must be 10MB or smaller")
  .refine((file) => ACCEPTED_DOCUMENT_TYPES.includes(file.type), "Only PDF, JPG, or PNG files are accepted");

export const BUSINESS_TYPES = [
  "RESTAURANT",
  "FAST_FOOD",
  "COFFEE_SHOP",
  "BAKERY_PATISSERIE",
  "DESSERT_SHOP",
  "FOOD_TRUCK",
  "OTHER",
] as const;

export const BUSINESS_TYPE_LABELS: Record<(typeof BUSINESS_TYPES)[number], string> = {
  RESTAURANT: "Restaurant",
  FAST_FOOD: "Fast food",
  COFFEE_SHOP: "Coffee shop",
  BAKERY_PATISSERIE: "Bakery & pâtisserie",
  DESSERT_SHOP: "Dessert shop",
  FOOD_TRUCK: "Food truck",
  OTHER: "Other",
};

export const PASSWORD_MISMATCH_MESSAGE = "Passwords do not match";
export const NO_OPEN_DAY_MESSAGE = "Select at least one opening day";
export const INVALID_HOURS_MESSAGE = "Opening and closing time must be different";

export function passwordsMatch(password: string, confirmPassword: string): boolean {
  return password === confirmPassword;
}

export function closesNextDay(opensAt: string, closesAt: string): boolean {
  return Boolean(opensAt && closesAt && closesAt < opensAt);
}

export function openingHoursIssues(hours: { isOpen: boolean; opensAt: string; closesAt: string }[]) {
  return {
    noOpenDay: hours.every((day) => !day.isOpen),
    invalidDayIndexes: hours.flatMap((day, index) =>
      day.isOpen && !(day.opensAt && day.closesAt && day.opensAt !== day.closesAt) ? [index] : [],
    ),
  };
}

const imageFile = z
  .instanceof(File)
  .refine((file) => file.size <= MAX_FILE_SIZE_BYTES, "Logo must be 10MB or smaller")
  .refine((file) => ["image/jpeg", "image/png", "image/webp"].includes(file.type), "Logo must be a JPG, PNG or WebP image");

export const DAYS_OF_WEEK = ["MONDAY", "TUESDAY", "WEDNESDAY", "THURSDAY", "FRIDAY", "SATURDAY", "SUNDAY"] as const;

export const DAY_LABELS: Record<(typeof DAYS_OF_WEEK)[number], string> = {
  MONDAY: "Monday",
  TUESDAY: "Tuesday",
  WEDNESDAY: "Wednesday",
  THURSDAY: "Thursday",
  FRIDAY: "Friday",
  SATURDAY: "Saturday",
  SUNDAY: "Sunday",
};

export const dayHoursSchema = z.object({
  day: z.enum(DAYS_OF_WEEK),
  isOpen: z.boolean(),
  opensAt: z.string(),
  closesAt: z.string(),
});

export type DayHours = z.infer<typeof dayHoursSchema>;

export const DEFAULT_OPENING_HOURS: DayHours[] = DAYS_OF_WEEK.map((day) => ({
  day,
  isOpen: true,
  opensAt: "08:00",
  closesAt: "22:00",
}));

export const registrationSchema = z
  .object({
  password: z.string().min(8, "Password must be at least 8 characters").max(128),
  confirmPassword: z.string().min(1, "Confirm your password"),
  logo: imageFile.optional(),
  legalName: z.string().min(2, "Legal business name is required"),
  displayName: z.string().min(2, "Display name is required"),
  businessPhoneNumber: z
    .string()
    .regex(/^\+[1-9]\d{7,14}$/, "Enter a valid phone number in international format"),
  businessEmail: z.string().email("Enter a valid email address"),
  businessType: z.enum(BUSINESS_TYPES),
  categoryIds: z.array(z.string()),
  suggestedCategories: z.array(z.string()),
  certificate: requiredFile,
  ownerFullName: z.string().min(2, "Owner full name is required"),
  ownerIdDocumentType: z.enum(["PASSPORT", "NATIONAL_ID"]),
  ownerIdFront: requiredFile,
  ownerIdBack: requiredFile,
  locationName: z.string().min(1, "Location name is required"),
  address: z.string().min(3, "Address is required"),
  openingHours: z.array(dayHoursSchema),
  city: z.string().min(1, "City is required"),
  province: z.string().min(1, "Province is required"),
  latitude: z.number().min(-90).max(90),
  longitude: z.number().min(-180).max(180),
  deliveryRadiusMeters: z.number().int().positive("Delivery radius must be greater than zero"),
})
  .superRefine((values, context) => {
    if (!passwordsMatch(values.password, values.confirmPassword)) {
      context.addIssue({ code: "custom", path: ["confirmPassword"], message: PASSWORD_MISMATCH_MESSAGE });
    }
    const hoursIssues = openingHoursIssues(values.openingHours);
    if (hoursIssues.noOpenDay) {
      context.addIssue({ code: "custom", path: ["openingHours"], message: NO_OPEN_DAY_MESSAGE });
    }
    for (const index of hoursIssues.invalidDayIndexes) {
      context.addIssue({
        code: "custom",
        path: ["openingHours", index, "closesAt"],
        message: INVALID_HOURS_MESSAGE,
      });
    }
  });

export type RegistrationFormValues = z.infer<typeof registrationSchema>;
