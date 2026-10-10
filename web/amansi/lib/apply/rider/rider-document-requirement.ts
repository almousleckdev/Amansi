import type { RiderDocumentType } from "@/lib/apply/rider-document-type";

export type RiderDocumentRequirement = {
  type: RiderDocumentType;
  required: boolean;
};
