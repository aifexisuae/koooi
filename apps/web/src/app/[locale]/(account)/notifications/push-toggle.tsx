"use client";

import { useEffect, useState } from "react";

import { firebaseVapidKey, firebaseWebConfig } from "@/lib/push-config";

import { registerWebPush, unregisterWebPush } from "./actions";

type Labels = {
  title: string;
  body: string;
  turnOn: string;
  turnOff: string;
  on: string;
  blocked: string;
  unsupported: string;
  failed: string;
};

type State = "checking" | "off" | "on" | "blocked" | "unsupported" | "busy";

const SW_URL = "/firebase-messaging-sw.js";

// Firebase is loaded only when the member opts in, so other pages never
// download it.
async function messaging() {
  const [{ getApps, initializeApp }, fm] = await Promise.all([
    import("firebase/app"),
    import("firebase/messaging"),
  ]);
  const app = getApps()[0] ?? initializeApp(firebaseWebConfig);
  return { fm, m: fm.getMessaging(app) };
}

async function currentToken(): Promise<string | null> {
  const registration = await navigator.serviceWorker.getRegistration(SW_URL);
  if (!registration) return null;
  const { fm, m } = await messaging();
  return fm.getToken(m, { vapidKey: firebaseVapidKey, serviceWorkerRegistration: registration });
}

/** Turns push on or off in this browser (S13-05). */
export function PushToggle({ labels }: { labels: Labels }) {
  const [state, setState] = useState<State>("checking");
  const [error, setError] = useState(false);

  useEffect(() => {
    let cancelled = false;
    (async () => {
      const supported =
        "serviceWorker" in navigator && "PushManager" in window && "Notification" in window;
      if (!supported) return "unsupported" as const;
      if (Notification.permission === "denied") return "blocked" as const;
      if (Notification.permission !== "granted") return "off" as const;
      const reg = await navigator.serviceWorker.getRegistration(SW_URL);
      if (!reg) return "off" as const;
      // Keep the server's copy current: tokens change now and then.
      const token = await currentToken().catch(() => null);
      if (token) await registerWebPush(token);
      return token ? ("on" as const) : ("off" as const);
    })().then((s) => {
      if (!cancelled) setState(s);
    });
    return () => {
      cancelled = true;
    };
  }, []);

  // Pushes that arrive while this tab is in front show as a browser note
  // here; the service worker shows the rest.
  useEffect(() => {
    if (state !== "on") return;
    let unsubscribe: (() => void) | undefined;
    messaging().then(({ fm, m }) => {
      unsubscribe = fm.onMessage(m, (p) => {
        if (p.notification?.title) {
          new Notification(p.notification.title, { body: p.notification.body ?? "" });
        }
      });
    });
    return () => unsubscribe?.();
  }, [state]);

  async function turnOn() {
    setError(false);
    setState("busy");
    try {
      const permission = await Notification.requestPermission();
      if (permission !== "granted") {
        setState(permission === "denied" ? "blocked" : "off");
        return;
      }
      await navigator.serviceWorker.register(SW_URL);
      await navigator.serviceWorker.ready;
      const token = await currentToken();
      if (!token || !(await registerWebPush(token))) throw new Error("no token");
      setState("on");
    } catch {
      setError(true);
      setState("off");
    }
  }

  async function turnOff() {
    setError(false);
    setState("busy");
    try {
      const token = await currentToken();
      if (token) {
        await unregisterWebPush(token);
        const { fm, m } = await messaging();
        await fm.deleteToken(m);
      }
      setState("off");
    } catch {
      setError(true);
      setState("on");
    }
  }

  const button =
    "min-h-12 self-start rounded-2xl px-5 font-bold disabled:opacity-60";
  return (
    <section aria-labelledby="push-t" className="flex flex-col gap-2 rounded-card bg-white p-4 shadow-soft">
      <h2 id="push-t" className="text-lg font-extrabold">
        {labels.title}
      </h2>
      <p className="text-muted">{labels.body}</p>
      {state === "unsupported" && <p>{labels.unsupported}</p>}
      {state === "blocked" && <p>{labels.blocked}</p>}
      {state === "on" && (
        <p role="status" className="font-semibold text-success">
          {labels.on}
        </p>
      )}
      {error && (
        <p role="alert" className="font-semibold text-danger">
          {labels.failed}
        </p>
      )}
      {(state === "off" || (state === "busy" && !error)) && (
        <button
          type="button"
          onClick={turnOn}
          disabled={state === "busy"}
          className={`${button} bg-primary text-on-primary hover:brightness-110`}
        >
          {labels.turnOn}
        </button>
      )}
      {state === "on" && (
        <button
          type="button"
          onClick={turnOff}
          className={`${button} border-[1.5px] border-line bg-white hover:border-primary`}
        >
          {labels.turnOff}
        </button>
      )}
    </section>
  );
}
