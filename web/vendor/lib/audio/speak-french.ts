const FRENCH = "fr-FR";
const CLEAR_RATE = 0.95;
const LONGEST_SPEECH_MS = 12_000;

function frenchVoice(): SpeechSynthesisVoice | null {
  const voices = window.speechSynthesis.getVoices().filter((voice) => voice.lang.toLowerCase().startsWith("fr"));
  const fromFrance = voices.filter((voice) => voice.lang.replace("_", "-") === FRENCH);
  const candidates = fromFrance.length > 0 ? fromFrance : voices;
  return candidates.find((voice) => /natural|google|premium|enhanced/i.test(voice.name)) ?? candidates[0] ?? null;
}

export function speakFrench(text: string): Promise<void> {
  if (typeof window === "undefined" || !("speechSynthesis" in window)) return Promise.resolve();
  return new Promise((resolve) => {
    const limit = setTimeout(() => {
      stopSpeaking();
      resolve();
    }, LONGEST_SPEECH_MS);
    const finish = () => {
      clearTimeout(limit);
      resolve();
    };
    const speech = new SpeechSynthesisUtterance(text);
    speech.lang = FRENCH;
    speech.voice = frenchVoice();
    speech.rate = CLEAR_RATE;
    speech.onend = finish;
    speech.onerror = finish;
    window.speechSynthesis.speak(speech);
  });
}

export function unlockSpeech(): void {
  if (typeof window === "undefined" || !("speechSynthesis" in window)) return;
  window.speechSynthesis.speak(new SpeechSynthesisUtterance(""));
}

export function stopSpeaking(): void {
  if (typeof window !== "undefined" && "speechSynthesis" in window) window.speechSynthesis.cancel();
}
