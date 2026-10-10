import { z } from "zod";
import type { ApplicationCopy } from "@/lib/i18n/application-copy";
import { E164_PATTERN } from "@/lib/validation/phone-number";
import { optionalImageSchema } from "@/lib/validation/optional-image-schema";
import { requiredFileSchema } from "@/lib/validation/required-file-schema";
import { BUSINESS_TYPES } from "./business-types";
import { DAYS_OF_WEEK } from "./days-of-week";
import { openingHoursIssues } from "./opening-hours-issues";

const MIN_PASSWORD_LENGTH = 8;
const MAX_PASSWORD_LENGTH = 128;

export function createVendorRegistrationSchema(messages: ApplicationCopy["validation"]) {
  const file = requiredFileSchema(messages);
  const text = z.string({ message: messages.required });
  return z
    .object({
      password: text.min(MIN_PASSWORD_LENGTH, messages.passwordMin).max(MAX_PASSWORD_LENGTH),
      confirmPassword: text.min(1, messages.required),
      logo: optionalImageSchema(messages),
      legalName: text.min(2, messages.minTwo),
      displayName: text.min(2, messages.minTwo),
      businessPhoneNumber: text.regex(E164_PATTERN, messages.invalidPhone),
      businessEmail: text.email(messages.invalidEmail),
      businessType: z.enum(BUSINESS_TYPES, { message: messages.required }),
      primaryCategoryId: text.min(1, messages.required),
      categoryIds: z.array(z.string()),
      suggestedCategories: z.array(z.string()),
      certificate: file,
      ownerFullName: text.min(2, messages.minTwo),
      ownerIdDocumentType: z.enum(["PASSPORT", "NATIONAL_ID"], { message: messages.required }),
      ownerIdFront: file,
      ownerIdBack: file,
      locationName: text.min(1, messages.required),
      address: text.min(3, messages.required),
      openingHours: z.array(
        z.object({
          day: z.enum(DAYS_OF_WEEK),
          isOpen: z.boolean(),
          opensAt: z.string(),
          closesAt: z.string(),
        }),
      ),
      city: text.min(1, messages.required),
      province: text.min(1, messages.required),
      latitude: z.number({ message: messages.locationPin }).min(-90).max(90),
      longitude: z.number({ message: messages.locationPin }).min(-180).max(180),
      deliveryRadiusMeters: z.number({ message: messages.radius }).int().positive(messages.radius),
    })
    .superRefine((values, context) => {
      if (values.password !== values.confirmPassword) {
        context.addIssue({ code: "custom", path: ["confirmPassword"], message: messages.passwordMismatch });
      }
      const issues = openingHoursIssues(values.openingHours);
      if (issues.noOpenDay) {
        context.addIssue({ code: "custom", path: ["openingHours"], message: messages.noOpenDay });
      }
      for (const index of issues.invalidDayIndexes) {
        context.addIssue({ code: "custom", path: ["openingHours", index, "closesAt"], message: messages.invalidHours });
      }
    });
}
