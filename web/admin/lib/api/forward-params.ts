export function forwardParams(request: Request, names: readonly string[]): string {
  const incoming = new URL(request.url).searchParams;
  const outgoing = new URLSearchParams();
  for (const name of names) {
    const value = incoming.get(name);
    if (value) outgoing.set(name, value);
  }
  return outgoing.toString();
}
