const FALLBACK_TITLE = "Naddina";
const ICON_PATH = "/logo/icon.png";

function readData(event) {
  try {
    const payload = event.data ? event.data.json() : {};
    return payload.data ?? {};
  } catch {
    return {};
  }
}

function safePath(path) {
  return typeof path === "string" && path.startsWith("/") && !path.startsWith("//") ? path : "/";
}

async function showOrForward(data) {
  const windows = await self.clients.matchAll({ type: "window", includeUncontrolled: true });
  windows.forEach((client) => client.postMessage({ source: "amansi-push", data }));
  if (windows.some((client) => client.focused)) return;
  await self.registration.showNotification(data.title || FALLBACK_TITLE, {
    body: data.body,
    icon: ICON_PATH,
    tag: data.notificationId,
    data: { path: safePath(data.path) },
  });
}

async function openPath(path) {
  const target = new URL(path, self.location.origin).href;
  const windows = await self.clients.matchAll({ type: "window", includeUncontrolled: true });
  const existing = windows.find((client) => new URL(client.url).origin === self.location.origin);
  if (!existing) {
    await self.clients.openWindow(target);
    return;
  }
  await existing.focus();
  await existing.navigate(target).catch(() => undefined);
}

self.addEventListener("push", (event) => {
  event.waitUntil(showOrForward(readData(event)));
});

self.addEventListener("notificationclick", (event) => {
  event.notification.close();
  event.waitUntil(openPath(safePath(event.notification.data && event.notification.data.path)));
});

self.addEventListener("install", () => self.skipWaiting());

self.addEventListener("activate", (event) => event.waitUntil(self.clients.claim()));
