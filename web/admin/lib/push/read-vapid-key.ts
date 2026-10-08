export function readVapidKey(): string | null {
  const key = process.env.NEXT_PUBLIC_FIREBASE_VAPID_KEY;
  return key !== undefined && key.length > 0 ? key : null;
}
