import { useSyncExternalStore } from "react";
import { sharedAudioContext } from "./shared-audio-context";
import { unlockSpeech } from "./speak-french";

const GESTURES = ["pointerdown", "keydown"] as const;

let speechUnlocked = false;

export function allowSound(): void {
  void sharedAudioContext()?.resume();
  if (speechUnlocked) return;
  speechUnlocked = true;
  unlockSpeech();
}

function subscribe(onChange: () => void): () => void {
  const audio = sharedAudioContext();
  audio?.addEventListener("statechange", onChange);
  GESTURES.forEach((gesture) => window.addEventListener(gesture, allowSound));
  void audio?.resume();
  return () => {
    audio?.removeEventListener("statechange", onChange);
    GESTURES.forEach((gesture) => window.removeEventListener(gesture, allowSound));
  };
}

const isAllowed = () => sharedAudioContext()?.state === "running";

export function useSoundAllowed(): boolean {
  return useSyncExternalStore(subscribe, isAllowed, () => false);
}
