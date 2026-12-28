import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { speakFrench } from "./speak-french";

class FakeUtterance {
  lang = "";
  voice: SpeechSynthesisVoice | null = null;
  rate = 1;
  onend: (() => void) | null = null;
  onerror: (() => void) | null = null;
  constructor(readonly text: string) {}
}

const voice = (lang: string, name: string) => ({ lang, name }) as SpeechSynthesisVoice;

describe("speakFrench", () => {
  const speak = vi.fn();
  const cancel = vi.fn();

  beforeEach(() => {
    vi.useFakeTimers();
    vi.clearAllMocks();
    const speechSynthesis = { speak, cancel, getVoices: () => [voice("en-US", "Samantha"), voice("fr-CA", "Amélie"), voice("fr-FR", "Thomas"), voice("fr-FR", "Google français")] };
    vi.stubGlobal("speechSynthesis", speechSynthesis);
    vi.stubGlobal("window", { speechSynthesis });
    vi.stubGlobal("SpeechSynthesisUtterance", FakeUtterance);
  });

  afterEach(() => {
    vi.useRealTimers();
    vi.unstubAllGlobals();
  });

  it("uses the best French voice and finishes with the sentence", async () => {
    const done = speakFrench("Bonjour");
    const spoken = speak.mock.calls[0][0] as FakeUtterance;
    spoken.onend?.();
    await done;

    expect(spoken).toMatchObject({ text: "Bonjour", lang: "fr-FR", voice: { name: "Google français" } });
    expect(cancel).not.toHaveBeenCalled();
  });

  it("clears a voice that is stuck so that the next sentence is heard", async () => {
    const done = speakFrench("Bonjour");
    await vi.advanceTimersByTimeAsync(12_000);
    await done;

    expect(cancel).toHaveBeenCalledTimes(1);
  });
});
