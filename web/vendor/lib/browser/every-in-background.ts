export function everyInBackground(milliseconds: number, run: () => void): () => void {
  if (typeof Worker === "undefined") {
    const timer = setInterval(run, milliseconds);
    return () => clearInterval(timer);
  }
  const ticker = new Worker(new URL("./ticker.worker.ts", import.meta.url));
  ticker.onmessage = run;
  ticker.postMessage(milliseconds);
  return () => ticker.terminate();
}
