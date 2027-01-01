/*
 * Web push service worker (S13-05). Shows pushes that arrive while no Koooi
 * tab is in front and opens the inbox when one is clicked. FCM delivers
 * standard Web Push messages, so no Firebase script is loaded here. The
 * text comes from the server, already in the member's language.
 */
self.addEventListener("push", (event) => {
  let payload = {};
  try {
    payload = event.data ? event.data.json() : {};
  } catch {
    payload = {};
  }
  const note = payload.notification || {};
  const data = payload.data || {};
  const link = (payload.fcmOptions && payload.fcmOptions.link) || "/";
  event.waitUntil(
    self.clients.matchAll({ type: "window", includeUncontrolled: true }).then((tabs) => {
      // An open, visible tab shows its own note (see push-toggle.tsx).
      if (tabs.some((t) => t.visibilityState === "visible")) return undefined;
      return self.registration.showNotification(note.title || "Koooi", {
        body: note.body || "",
        icon: "/favicon.ico",
        tag: data.kind || "koooi",
        data: { link },
      });
    }),
  );
});

self.addEventListener("notificationclick", (event) => {
  event.notification.close();
  const link = (event.notification.data && event.notification.data.link) || "/";
  const url = new URL(link, self.location.origin);
  // Only ever open this site.
  const target = url.origin === self.location.origin ? url.href : self.location.origin;
  event.waitUntil(
    self.clients.matchAll({ type: "window", includeUncontrolled: true }).then((tabs) => {
      const tab = tabs.find((t) => t.url.startsWith(self.location.origin));
      if (tab) return tab.navigate(target).then((t) => (t || tab).focus());
      return self.clients.openWindow(target);
    }),
  );
});
