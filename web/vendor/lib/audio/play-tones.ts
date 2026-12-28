import { sharedAudioContext } from "./shared-audio-context";
import type { Tone } from "./tone";

const SILENCE = 0.0001;
const ATTACK_SECONDS = 0.02;

export function playTones(tones: Tone[], volume: number): void {
  try {
    const audio = sharedAudioContext();
    if (!audio) return;
    void audio.resume();
    const now = audio.currentTime;
    tones.forEach(({ frequency, startsAt, lasts }) => {
      const oscillator = audio.createOscillator();
      const gain = audio.createGain();
      const start = now + startsAt;
      oscillator.type = "sine";
      oscillator.frequency.value = frequency;
      gain.gain.setValueAtTime(SILENCE, start);
      gain.gain.exponentialRampToValueAtTime(volume, start + ATTACK_SECONDS);
      gain.gain.exponentialRampToValueAtTime(SILENCE, start + lasts);
      oscillator.connect(gain).connect(audio.destination);
      oscillator.start(start);
      oscillator.stop(start + lasts);
    });
  } catch {
    return;
  }
}
