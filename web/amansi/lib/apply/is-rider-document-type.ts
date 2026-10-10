import type { RiderDocumentType } from "./rider-document-type";
import { RIDER_DOCUMENT_TYPES } from "./rider-document-types";

export function isRiderDocumentType(value: string | null): value is RiderDocumentType {
  return value !== null && (RIDER_DOCUMENT_TYPES as readonly string[]).includes(value);
}
