let playing: HTMLAudioElement | null = null;

export async function playExclusively(audio: HTMLAudioElement): Promise<void> {
  if (playing !== audio) playing?.pause();
  playing = audio;
  await audio.play();
}

export function pausePlaying(): void {
  playing?.pause();
}
