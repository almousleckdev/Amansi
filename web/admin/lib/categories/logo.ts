import { IMAGE_ACCEPT, MAX_IMAGE_BYTES, imageProblem } from "./image-problem";

export const LOGO_ACCEPT = IMAGE_ACCEPT;
export const MAX_LOGO_BYTES = MAX_IMAGE_BYTES;

export function logoProblem(file: File | null): string | null {
  if (file === null) return "Choose a logo.";
  return imageProblem(file, "logo");
}
