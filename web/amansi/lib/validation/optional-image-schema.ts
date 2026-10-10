import { z } from "zod";
import type { ApplicationCopy } from "@/lib/i18n/application-copy";
import { IMAGE_MIME_TYPES, MAX_DOCUMENT_BYTES } from "./document-file-rules";

export function optionalImageSchema(messages: ApplicationCopy["validation"]) {
  return z
    .custom<File>((value) => value instanceof File)
    .refine((file) => file.size <= MAX_DOCUMENT_BYTES, messages.fileTooLarge)
    .refine((file) => IMAGE_MIME_TYPES.includes(file.type), messages.imageType)
    .optional();
}
