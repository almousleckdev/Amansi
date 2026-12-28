export async function runInOneTab(name: string, signal: AbortSignal, work: () => Promise<void>): Promise<void> {
  if (typeof navigator === "undefined" || !navigator.locks) {
    await work();
    return;
  }
  try {
    await navigator.locks.request(name, { signal }, work);
  } catch (failure) {
    if (!signal.aborted) throw failure;
  }
}
