export function realtimeSocketUrl(apiBaseUrl: string, endpoint: string): string {
  const base = apiBaseUrl.endsWith("/") ? apiBaseUrl.slice(0, -1) : apiBaseUrl;
  return base.replace(/^http/, "ws") + endpoint;
}
