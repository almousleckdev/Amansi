import { z } from "zod";
import type { ApplicationCopy } from "@/lib/i18n/application-copy";

export function createRiderPersonalSchema(messages: ApplicationCopy["validation"]) {
  const required = z.string({ message: messages.required }).trim().min(1, messages.required);
  return z.object({
    firstName: required,
    lastName: required,
    province: required,
    city: required,
    emergencyName: required,
    emergencyRelationship: required,
    emergencyPhone: required,
  });
}
