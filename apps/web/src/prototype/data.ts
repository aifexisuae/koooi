/**
 * Synthetic sample data for the Phase 1 web prototype. Nothing here is
 * real: people, posts, shops and offers are invented and spot coordinates
 * are approximate public localities. Mirrors apps/mobile/lib/prototype.
 * Phase 3 replaces this with backend data; no business rules live here.
 */
import type { Locale } from "@/i18n/config";

export type LocalText = { en: string; ml: string; hi?: string; ar?: string };

/** Sample text in the page language. Hindi and Arabic fall back to English. */
export function tx(locale: Locale, text: LocalText): string {
  return text[locale] ?? text.en;
}

export type Habitat = "freshwater" | "brackish" | "marine";
export type WaterType = "backwater" | "river" | "sea" | "reservoir" | "pond";

export type Species = {
  id: string;
  common: LocalText;
  malayalam: string;
  scientific: string;
  habitat: Habitat;
  colour: string;
};

export type Spot = {
  id: string;
  name: LocalText;
  district: LocalText;
  lat: number;
  lng: number;
  water: WaterType;
  access: LocalText;
  shop?: boolean;
};

export type Catch = {
  id: string;
  speciesId: string;
  spotId: string;
  caughtAt: string;
  weightKg: number;
  released?: boolean;
};

export type Post = {
  id: string;
  author: string;
  district: LocalText;
  body: LocalText;
  postedAt: string;
  reactions: number;
  comments: number;
  speciesId?: string;
};

export type ClubEvent = {
  id: string;
  club: LocalText;
  title: LocalText;
  startsAt: string;
  district: LocalText;
  entries: number;
};

export type Shop = {
  id: string;
  name: LocalText;
  district: LocalText;
  hours: string;
  verified: boolean;
};

export type Offer = {
  id: string;
  shopId: string;
  title: LocalText;
  terms: LocalText;
  validUntil: string;
  sponsored?: boolean;
};

const d = {
  alappuzha: { en: "Alappuzha", ml: "ആലപ്പുഴ" },
  kottayam: { en: "Kottayam", ml: "കോട്ടയം" },
  ernakulam: { en: "Ernakulam", ml: "എറണാകുളം" },
  thrissur: { en: "Thrissur", ml: "തൃശ്ശൂർ" },
  kozhikode: { en: "Kozhikode", ml: "കോഴിക്കോട്" },
  kollam: { en: "Kollam", ml: "കൊല്ലം" },
  tvm: { en: "Thiruvananthapuram", ml: "തിരുവനന്തപുരം" },
} satisfies Record<string, LocalText>;

export const species: Species[] = [
  { id: "pearl-spot", common: { en: "Pearl spot", ml: "കരിമീൻ", hi: "पर्ल स्पॉट", ar: "سمكة البقعة اللؤلؤية" }, malayalam: "കരിമീൻ", scientific: "Etroplus suratensis", habitat: "brackish", colour: "#16834F" },
  { id: "asian-seabass", common: { en: "Asian seabass", ml: "കാളാഞ്ചി", hi: "भेटकी", ar: "القاروص الآسيوي" }, malayalam: "കാളാഞ്ചി", scientific: "Lates calcarifer", habitat: "brackish", colour: "#3D5AFE" },
  { id: "striped-snakehead", common: { en: "Striped snakehead", ml: "വരാൽ", hi: "सौल", ar: "رأس الأفعى المخطط" }, malayalam: "വരാൽ", scientific: "Channa striata", habitat: "freshwater", colour: "#7B4AE2" },
  { id: "mangrove-red-snapper", common: { en: "Mangrove red snapper", ml: "ചെമ്പല്ലി", hi: "लाल स्नैपर", ar: "النهاش الأحمر" }, malayalam: "ചെമ്പല്ലി", scientific: "Lutjanus argentimaculatus", habitat: "marine", colour: "#D9381E" },
  { id: "giant-trevally", common: { en: "Giant trevally", ml: "വറ്റ", hi: "जायंट ट्रेवली", ar: "الجش العملاق" }, malayalam: "വറ്റ", scientific: "Caranx ignobilis", habitat: "marine", colour: "#0B7A8F" },
  { id: "indian-mackerel", common: { en: "Indian mackerel", ml: "അയല", hi: "बांगड़ा", ar: "الماكريل الهندي" }, malayalam: "അയല", scientific: "Rastrelliger kanagurta", habitat: "marine", colour: "#1A5CFF" },
  { id: "milkfish", common: { en: "Milkfish", ml: "പൂമീൻ", hi: "मिल्कफिश", ar: "سمك الحليب" }, malayalam: "പൂമീൻ", scientific: "Chanos chanos", habitat: "brackish", colour: "#00796B" },
  { id: "flathead-mullet", common: { en: "Flathead grey mullet", ml: "തിരുത", hi: "मुलेट", ar: "البوري" }, malayalam: "തിരുത", scientific: "Mugil cephalus", habitat: "brackish", colour: "#B4308C" },
];

/** Public places only: private spots never appear on the web. */
export const spots: Spot[] = [
  { id: "kumarakom", name: { en: "Vembanad shore, Kumarakom", ml: "വേമ്പനാട് തീരം, കുമരകം" }, district: d.kottayam, lat: 9.61, lng: 76.43, water: "backwater", access: { en: "Public jetty, walk-in", ml: "പൊതു ജെട്ടി, നടന്നെത്താം" } },
  { id: "thottappally", name: { en: "Thottappally spillway", ml: "തോട്ടപ്പള്ളി സ്പിൽവേ" }, district: d.alappuzha, lat: 9.31, lng: 76.38, water: "backwater", access: { en: "Roadside, parking nearby", ml: "റോഡരികിൽ, പാർക്കിംഗ് ഉണ്ട്" } },
  { id: "fort-kochi", name: { en: "Fort Kochi breakwater", ml: "ഫോർട്ട് കൊച്ചി പുലിമുട്ട്" }, district: d.ernakulam, lat: 9.97, lng: 76.24, water: "sea", access: { en: "Public, busy at weekends", ml: "പൊതു സ്ഥലം, വാരാന്ത്യങ്ങളിൽ തിരക്ക്" }, shop: true },
  { id: "chettuva", name: { en: "Chettuva estuary", ml: "ചേറ്റുവ അഴിമുഖം" }, district: d.thrissur, lat: 10.53, lng: 76.05, water: "backwater", access: { en: "Boat or bank, check tide", ml: "വള്ളം അല്ലെങ്കിൽ കര, വേലിയേറ്റം നോക്കുക" } },
  { id: "beypore", name: { en: "Beypore pulimuttu", ml: "ബേപ്പൂർ പുലിമുട്ട്" }, district: d.kozhikode, lat: 11.17, lng: 75.8, water: "sea", access: { en: "Public, evening crowd", ml: "പൊതു സ്ഥലം, വൈകുന്നേരം തിരക്ക്" } },
  { id: "ashtamudi", name: { en: "Ashtamudi lake edge", ml: "അഷ്ടമുടി കായലോരം" }, district: d.kollam, lat: 8.95, lng: 76.6, water: "backwater", access: { en: "Village path, ask locally", ml: "ഗ്രാമവഴി, നാട്ടുകാരോട് ചോദിക്കുക" }, shop: true },
  { id: "neyyar", name: { en: "Neyyar reservoir", ml: "നെയ്യാർ ജലസംഭരണി" }, district: d.tvm, lat: 8.53, lng: 77.15, water: "reservoir", access: { en: "Permit may be needed", ml: "അനുമതി വേണ്ടിവന്നേക്കാം" } },
];

export const catches: Catch[] = [
  { id: "c1", speciesId: "pearl-spot", spotId: "kumarakom", caughtAt: "2026-12-06T06:40:00+05:30", weightKg: 0.45 },
  { id: "c2", speciesId: "asian-seabass", spotId: "thottappally", caughtAt: "2026-12-02T18:15:00+05:30", weightKg: 2.8, released: true },
  { id: "c4", speciesId: "giant-trevally", spotId: "fort-kochi", caughtAt: "2026-11-20T17:30:00+05:30", weightKg: 3.6, released: true },
  { id: "c5", speciesId: "pearl-spot", spotId: "ashtamudi", caughtAt: "2026-11-14T06:20:00+05:30", weightKg: 0.3 },
  { id: "c6", speciesId: "mangrove-red-snapper", spotId: "beypore", caughtAt: "2026-10-30T19:10:00+05:30", weightKg: 1.9 },
  { id: "c7", speciesId: "flathead-mullet", spotId: "chettuva", caughtAt: "2026-10-18T08:00:00+05:30", weightKg: 0.9 },
];

export const posts: Post[] = [
  { id: "p1", author: "Anu K.", district: d.kottayam, speciesId: "pearl-spot", body: { en: "First karimeen of the season on a simple float rig. Released two small ones.", ml: "ഈ സീസണിലെ ആദ്യ കരിമീൻ, ലളിതമായ ഫ്ലോട്ട് റിഗിൽ. രണ്ട് ചെറിയവയെ തിരികെ വിട്ടു." }, postedAt: "2026-12-07T07:12:00+05:30", reactions: 42, comments: 6 },
  { id: "p2", author: "Rahul M.", district: d.ernakulam, speciesId: "giant-trevally", body: { en: "Evening popper session at the breakwater. Strong current after 5 pm, bring a heavier leader.", ml: "പുലിമുട്ടിൽ വൈകുന്നേരം പോപ്പർ. 5 മണിക്ക് ശേഷം ശക്തമായ ഒഴുക്ക്, കട്ടിയുള്ള ലീഡർ കരുതുക." }, postedAt: "2026-12-06T20:40:00+05:30", reactions: 87, comments: 14 },
  { id: "p3", author: "Sneha P.", district: d.kollam, body: { en: "Beginner question: which hook size for pearl spot? My bait keeps getting stolen.", ml: "തുടക്കക്കാരിയുടെ ചോദ്യം: കരിമീനിന് ഏത് വലുപ്പമുള്ള ചൂണ്ട? ഇര മുഴുവൻ കൊണ്ടുപോകുന്നു." }, postedAt: "2026-12-05T16:03:00+05:30", reactions: 19, comments: 23 },
];

export const events: ClubEvent[] = [
  { id: "e1", club: { en: "Vembanad Anglers Club", ml: "വേമ്പനാട് ആംഗ്ലേഴ്സ് ക്ലബ്" }, title: { en: "Pearl spot catch and release day", ml: "കരിമീൻ പിടിച്ച് വിടൽ ദിനം" }, startsAt: "2026-12-20T06:00:00+05:30", district: d.kottayam, entries: 34 },
  { id: "e2", club: { en: "Malabar Shore Casters", ml: "മലബാർ ഷോർ കാസ്റ്റേഴ്സ്" }, title: { en: "New year shore casting meet", ml: "പുതുവർഷ കരച്ചൂണ്ട സംഗമം" }, startsAt: "2027-01-03T05:30:00+05:30", district: d.kozhikode, entries: 18 },
];

export const shops: Shop[] = [
  { id: "s1", name: { en: "Cochin Tackle House", ml: "കൊച്ചിൻ ടാക്കിൾ ഹൗസ്" }, district: d.ernakulam, hours: "09:00–20:00", verified: true },
  { id: "s2", name: { en: "Ashtamudi Bait & Line", ml: "അഷ്ടമുടി ബെയ്റ്റ് & ലൈൻ" }, district: d.kollam, hours: "06:00–13:00", verified: true },
  { id: "s3", name: { en: "Malabar Rods", ml: "മലബാർ റോഡ്സ്" }, district: d.kozhikode, hours: "10:00–19:30", verified: false },
];

export const offers: Offer[] = [
  { id: "o1", shopId: "s1", title: { en: "10% off braided line", ml: "ബ്രെയ്ഡഡ് ലൈനിന് 10% കിഴിവ്", hi: "ब्रेडेड लाइन पर 10% छूट", ar: "خصم 10% على الخيط المضفّر" }, terms: { en: "One claim per person. Show the code at the counter.", ml: "ഒരാൾക്ക് ഒരു തവണ. കൗണ്ടറിൽ കോഡ് കാണിക്കുക." }, validUntil: "2026-12-31T23:59:00+05:30", sponsored: true },
  { id: "o2", shopId: "s2", title: { en: "Free bait pack with any rod", ml: "ഏത് ചൂണ്ടക്കോലിനൊപ്പവും സൗജന്യ ഇര പായ്ക്ക്" }, terms: { en: "While stocks last. Morning hours only.", ml: "സ്റ്റോക്ക് ഉള്ളിടത്തോളം. രാവിലെ മാത്രം." }, validUntil: "2027-01-15T23:59:00+05:30" },
];

export const advisory: LocalText = {
  en: "Rough sea expected along the north Kerala coast. Avoid breakwaters and rocks.",
  ml: "വടക്കൻ കേരള തീരത്ത് കടൽ പ്രക്ഷുബ്ധമാകാൻ സാധ്യത. പുലിമുട്ടുകളും പാറകളും ഒഴിവാക്കുക.",
  hi: "उत्तरी केरल तट पर समुद्र उग्र रहने की संभावना। ब्रेकवाटर और चट्टानों से दूर रहें।",
  ar: "يُتوقع بحر هائج على ساحل شمال كيرالا. تجنب حواجز الأمواج والصخور.",
};

export const speciesById = (id: string) => species.find((s) => s.id === id);
export const spotById = (id: string) => spots.find((s) => s.id === id);
export const shopById = (id: string) => shops.find((s) => s.id === id);

/** Region time zone (FR-23). Kerala today; comes from region config later. */
export const regionTimeZone = "Asia/Kolkata";
