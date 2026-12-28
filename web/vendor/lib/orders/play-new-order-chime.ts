import { playTones } from "@/lib/audio/play-tones";

const CHIME_VOLUME = 0.5;

export const NEW_ORDER_CHIME_MS = 1_100;

export function playNewOrderChime(): void {
  playTones(
    [
      { frequency: 784, startsAt: 0, lasts: 0.35 },
      { frequency: 988, startsAt: 0.22, lasts: 0.35 },
      { frequency: 1319, startsAt: 0.44, lasts: 0.6 },
    ],
    CHIME_VOLUME,
  );
}
