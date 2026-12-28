const UUID = "[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}";

const ROUTES: Array<{ method: string; pattern: RegExp }> = [
  { method: "POST", pattern: /^ws-ticket$/ },
  { method: "GET", pattern: /^unread-count$/ },
  { method: "GET", pattern: /^conversations$/ },
  { method: "POST", pattern: /^conversations\/orders$/ },
  { method: "GET", pattern: new RegExp(`^conversations/${UUID}$`, "i") },
  { method: "DELETE", pattern: new RegExp(`^conversations/${UUID}$`, "i") },
  { method: "GET", pattern: new RegExp(`^conversations/${UUID}/messages$`, "i") },
  { method: "POST", pattern: new RegExp(`^conversations/${UUID}/messages$`, "i") },
  { method: "POST", pattern: new RegExp(`^conversations/${UUID}/read$`, "i") },
  { method: "POST", pattern: new RegExp(`^conversations/${UUID}/images$`, "i") },
  { method: "POST", pattern: new RegExp(`^conversations/${UUID}/voice-notes$`, "i") },
];

export function isAllowedChatRoute(method: string, segments: string[]): boolean {
  const path = segments.join("/");
  return ROUTES.some((route) => route.method === method && route.pattern.test(path));
}
