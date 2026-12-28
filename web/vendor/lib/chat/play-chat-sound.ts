import { playTones } from "@/lib/audio/play-tones";

const CHAT_VOLUME = 0.25;

export function playChatSound(): void {
  playTones(
    [
      { frequency: 880, startsAt: 0, lasts: 0.22 },
      { frequency: 1175, startsAt: 0.13, lasts: 0.22 },
    ],
    CHAT_VOLUME,
  );
}
