import type { ChatRecording } from "./chat-recording";
import { LONGEST_VOICE_MS, SHORTEST_VOICE_MS } from "./voice-limits";

const PREFERRED_TYPES = ["audio/webm;codecs=opus", "audio/webm", "audio/mp4", "audio/ogg;codecs=opus"];
const BITS_PER_SECOND = 64_000;

export class VoiceRecorder {
  private readonly chunks: Blob[] = [];
  private readonly startedAt = Date.now();
  private readonly finished: Promise<void>;
  private stoppedAt: number | null = null;

  private constructor(
    private readonly stream: MediaStream,
    private readonly recorder: MediaRecorder,
  ) {
    this.finished = new Promise((resolve) => recorder.addEventListener("stop", () => resolve(), { once: true }));
    recorder.addEventListener("dataavailable", (event) => this.chunks.push(event.data));
    recorder.start();
  }

  static async start(): Promise<VoiceRecorder> {
    const stream = await navigator.mediaDevices.getUserMedia({ audio: true });
    try {
      const mimeType = PREFERRED_TYPES.find((type) => MediaRecorder.isTypeSupported(type));
      return new VoiceRecorder(stream, new MediaRecorder(stream, { mimeType, audioBitsPerSecond: BITS_PER_SECOND }));
    } catch (failure) {
      stream.getTracks().forEach((track) => track.stop());
      throw failure;
    }
  }

  elapsedMs(): number {
    return Math.min((this.stoppedAt ?? Date.now()) - this.startedAt, LONGEST_VOICE_MS);
  }

  stop(): void {
    if (this.stoppedAt !== null) return;
    this.stoppedAt = Date.now();
    if (this.recorder.state !== "inactive") this.recorder.stop();
    this.stream.getTracks().forEach((track) => track.stop());
  }

  async finish(): Promise<ChatRecording | null> {
    this.stop();
    await this.finished;
    const durationMs = this.elapsedMs();
    if (durationMs < SHORTEST_VOICE_MS) return null;
    const type = this.recorder.mimeType.split(";")[0];
    return { file: new File(this.chunks, "voice", { type }), durationMs };
  }
}
