import { z } from "zod";
import { imageFile, requiredFile } from "./document-file";
import { BUSINESS_TYPES } from "./registration-schema";

export const resubmissionSchema = z.object({
  legalName: z.string().min(2, "Legal business name is required"),
  displayName: z.string().min(2, "Display name is required"),
  businessPhoneNumber: z
    .string()
    .regex(/^\+[1-9]\d{7,14}$/, "Enter a valid phone number in international format"),
  businessEmail: z.string().email("Enter a valid email address"),
  businessType: z.enum(BUSINESS_TYPES),
  primaryCategoryId: z.string().min(1, "Select your primary category"),
  categoryIds: z.array(z.string()),
  ownerFullName: z.string().min(2, "Owner full name is required"),
  ownerIdDocumentType: z.enum(["PASSPORT", "NATIONAL_ID"]),
  certificate: requiredFile.optional(),
  logo: imageFile.optional(),
  ownerIdFront: requiredFile.optional(),
  ownerIdBack: requiredFile.optional(),
});
