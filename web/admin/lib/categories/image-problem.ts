export const IMAGE_ACCEPT = "image/jpeg,image/png,image/webp";
export const MAX_IMAGE_BYTES = 5 * 1024 * 1024;

const ACCEPTED_TYPES = new Set(IMAGE_ACCEPT.split(","));

export function imageProblem(file: File, label: string): string | null {
  if (!ACCEPTED_TYPES.has(file.type)) return `The ${label} must be a JPG, PNG or WebP image.`;
  if (file.size > MAX_IMAGE_BYTES) return `The ${label} must be smaller than 5 MB.`;
  return null;
}
