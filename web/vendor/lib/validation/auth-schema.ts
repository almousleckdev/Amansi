import { z } from "zod";

const phoneNumberSchema = z
  .string()
  .min(1, "Phone number is required")
  .regex(/^\+[1-9]\d{7,14}$/, "Enter a valid phone number in international format, e.g. +22370000000");

export const phoneRequestSchema = z.object({
  phoneNumber: phoneNumberSchema,
});
export type PhoneRequestValues = z.infer<typeof phoneRequestSchema>;

export const otpVerifySchema = z.object({
  phoneNumber: phoneNumberSchema,
  code: z.string().regex(/^\d{4}$/, "Enter the 4-digit code"),
});
export type OtpVerifyValues = z.infer<typeof otpVerifySchema>;

export const passwordLoginSchema = z.object({
  phoneNumber: phoneNumberSchema,
  password: z.string().min(1, "Password is required"),
});
export type PasswordLoginValues = z.infer<typeof passwordLoginSchema>;
