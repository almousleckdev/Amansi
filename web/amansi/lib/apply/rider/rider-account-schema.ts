import { z } from "zod";
import type { ApplicationCopy } from "@/lib/i18n/application-copy";

const MIN_PASSWORD_LENGTH = 8;
const MAX_PASSWORD_LENGTH = 128;

export function createRiderAccountSchema(messages: ApplicationCopy["validation"]) {
  const accepted = z.literal(true, { message: messages.required });
  return z
    .object({
      password: z.string().min(MIN_PASSWORD_LENGTH, messages.passwordMin).max(MAX_PASSWORD_LENGTH),
      confirmPassword: z.string().min(1, messages.required),
      terms: accepted,
      privacy: accepted,
      codeOfConduct: accepted,
      goodStanding: accepted,
    })
    .refine((values) => values.password === values.confirmPassword, {
      path: ["confirmPassword"],
      message: messages.passwordMismatch,
    });
}
