import { z } from "zod";

const MAX_FILE_SIZE_BYTES = 10 * 1024 * 1024;

const ACCEPTED_DOCUMENT_TYPES = ["application/pdf", "image/jpeg", "image/png"];

export const requiredFile = z
  .instanceof(File, { message: "This document is required" })
  .refine((file) => file.size > 0, "This document is required")
  .refine((file) => file.size <= MAX_FILE_SIZE_BYTES, "File must be 10MB or smaller")
  .refine((file) => ACCEPTED_DOCUMENT_TYPES.includes(file.type), "Only PDF, JPG, or PNG files are accepted");

export const imageFile = z
  .instanceof(File)
  .refine((file) => file.size <= MAX_FILE_SIZE_BYTES, "Logo must be 10MB or smaller")
  .refine((file) => ["image/jpeg", "image/png", "image/webp"].includes(file.type), "Logo must be a JPG, PNG or WebP image");
