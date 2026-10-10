import type { LegalDocumentKey } from "./legal-document";
import { LEGAL_DOCUMENTS } from "./legal-documents";

export function isLegalDocument(value: string): value is LegalDocumentKey {
  return (LEGAL_DOCUMENTS as readonly string[]).includes(value);
}
