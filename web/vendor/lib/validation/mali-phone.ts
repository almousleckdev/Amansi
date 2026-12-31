export const MALI_COUNTRY_CODE = "+223";
export const MALI_LOCAL_NUMBER_LENGTH = 8;

export function toLocalDigits(fullValue: string): string {
  const digitsOnly = fullValue.startsWith(MALI_COUNTRY_CODE)
    ? fullValue.slice(MALI_COUNTRY_CODE.length)
    : fullValue.replace(/^\+/, "");
  return digitsOnly.replace(/\D/g, "");
}
