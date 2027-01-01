/**
 * Public Firebase settings for web push (S13-05). All are client
 * identifiers, visible in the browser by design; the sending key stays in
 * Supabase function secrets. Push is offered only when every value is set.
 */
export const firebaseWebConfig = {
  apiKey: process.env.NEXT_PUBLIC_FIREBASE_API_KEY ?? "",
  projectId: process.env.NEXT_PUBLIC_FIREBASE_PROJECT_ID ?? "",
  messagingSenderId: process.env.NEXT_PUBLIC_FIREBASE_MESSAGING_SENDER_ID ?? "",
  appId: process.env.NEXT_PUBLIC_FIREBASE_APP_ID ?? "",
};

export const firebaseVapidKey = process.env.NEXT_PUBLIC_FIREBASE_VAPID_KEY ?? "";

export const webPushConfigured =
  Object.values(firebaseWebConfig).every((v) => v.length > 0) && firebaseVapidKey.length > 0;
