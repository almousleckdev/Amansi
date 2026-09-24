import { z } from "zod";

export const MIN_PASSWORD_LENGTH = 8;

export const profileSchema = z.object({
  displayName: z.string().trim().max(120, "Name is too long"),
  email: z.string().trim().max(254, "Email is too long").refine((value) => value === "" || z.string().email().safeParse(value).success, "Enter a valid email address"),
  phone: z
    .string()
    .trim()
    .refine((value) => value === "" || /^\+[1-9]\d{7,14}$/.test(value), "Use international format, for example +22370123456"),
});

export type ProfileFormValues = z.infer<typeof profileSchema>;

export const changePasswordSchema = z
  .object({
    currentPassword: z.string().min(1, "Enter your current password"),
    newPassword: z.string().min(MIN_PASSWORD_LENGTH, `Use at least ${MIN_PASSWORD_LENGTH} characters`).max(128, "Password is too long"),
    confirmPassword: z.string().min(1, "Confirm your new password"),
  })
  .refine((values) => values.newPassword === values.confirmPassword, {
    path: ["confirmPassword"],
    message: "Passwords do not match",
  })
  .refine((values) => values.newPassword !== values.currentPassword, {
    path: ["newPassword"],
    message: "Choose a password different from the current one",
  });

export type ChangePasswordFormValues = z.infer<typeof changePasswordSchema>;
