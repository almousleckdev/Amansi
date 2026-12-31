export const VISIT_CHOICES = [60, 90, 120, 150, 180, 210, 240];
export const NOTICE_CHOICES = [2, 3, 4, 6, 12, 24, 48];
export const LARGEST_PARTY_CHOICES = [2, 4, 6, 8, 10, 12, 15, 20];
export const MOST_FIRST_TABLES = 200;
export const HIGHEST_TABLE_NUMBER = 999;
export const MOST_SEATS = 20;
export const LONGEST_AREA = 40;

export function parseWhole(value: string, least: number, most: number): number | null {
  if (!/^\d+$/.test(value)) return null;
  const number = Number(value);
  return number >= least && number <= most ? number : null;
}

export function describeVisit(minutes: number): string {
  return minutes % 60 === 0 ? `${minutes / 60} h` : `${Math.floor(minutes / 60)} h 30`;
}
