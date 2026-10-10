import { z } from "zod";
import type { ApplicationCopy } from "@/lib/i18n/application-copy";
import { DOCUMENT_MIME_TYPES, MAX_DOCUMENT_BYTES } from "./document-file-rules";

export function requiredFileSchema(messages: ApplicationCopy["validation"]) {
  return z
    .custom<File>((value) => value instanceof File && value.size > 0, { message: messages.fileRequired })
    .refine((file) => file.size <= MAX_DOCUMENT_BYTES, messages.fileTooLarge)
    .refine((file) => DOCUMENT_MIME_TYPES.includes(file.type), messages.fileType);
}
