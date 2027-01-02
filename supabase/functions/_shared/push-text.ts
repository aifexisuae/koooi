// Push text in the member's language (D-31: ml, en, hi, ar). The social and
// support lines match the app inbox; nobody is named. Kept free of imports
// so it can be unit tested outside Deno.

export type Locale = "ml" | "en" | "hi" | "ar";
export type PushInput = {
  kind: string;
  count: number;
  payload: Record<string, unknown>;
  subject: string | null;
  locale: string;
};

type Strings = {
  app: string;
  comment: string;
  like1: string;
  likeN: string;
  follow: string;
  removed: string;
  appealUpheld: string;
  appealOverturned: string;
  ticketReply: string;
  tideTitle: string;
  tideBody: string;
  gearTitle1: string;
  gearTitleN: string;
  gearLine: string;
  eventTitle: string;
  eventBody: string;
  eventFallback: string;
  advisoryDanger: string;
  advisoryCaution: string;
  advisoryFallback: string;
};

const STRINGS: Record<Locale, Strings> = {
  en: {
    app: "Koooi",
    comment: "Someone commented on your post.",
    like1: "Someone liked your post.",
    likeN: "{count} people liked your post.",
    follow: "Someone started following you.",
    removed: "A moderator removed something you posted. Tap to see why or appeal.",
    appealUpheld: "Your appeal was reviewed. The removal stands.",
    appealOverturned: "Your appeal was accepted. Your post is visible again.",
    ticketReply: "Koooi support answered your question. Tap to read it.",
    tideTitle: "Good fishing window tomorrow 🎣",
    tideBody: "{start} to {end}: the tide turns while wind and swell stay calm.",
    gearTitle1: "1 gear task needs attention",
    gearTitleN: "{count} gear tasks need attention",
    gearLine: "Line on {gear}",
    eventTitle: "{club}: event tomorrow",
    eventBody: "Starts at {time}.",
    eventFallback: "A club event starts tomorrow.",
    advisoryDanger: "Safety warning",
    advisoryCaution: "Safety notice",
    advisoryFallback: "There is a new notice for your district.",
  },
  ml: {
    app: "Koooi",
    comment: "നിങ്ങളുടെ പോസ്റ്റിൽ ഒരാൾ കമന്റ് ചെയ്തു.",
    like1: "ഒരാൾ നിങ്ങളുടെ പോസ്റ്റ് ലൈക്ക് ചെയ്തു.",
    likeN: "{count} പേർ നിങ്ങളുടെ പോസ്റ്റ് ലൈക്ക് ചെയ്തു.",
    follow: "ഒരാൾ നിങ്ങളെ പിന്തുടരാൻ തുടങ്ങി.",
    removed: "നിങ്ങൾ പോസ്റ്റ് ചെയ്ത ഒന്ന് മോഡറേറ്റർ നീക്കം ചെയ്തു. കാരണം കാണാനോ അപ്പീൽ നൽകാനോ ടാപ്പ് ചെയ്യുക.",
    appealUpheld: "നിങ്ങളുടെ അപ്പീൽ പരിശോധിച്ചു. നീക്കം ചെയ്തത് തുടരും.",
    appealOverturned: "നിങ്ങളുടെ അപ്പീൽ അംഗീകരിച്ചു. പോസ്റ്റ് വീണ്ടും ദൃശ്യമാണ്.",
    ticketReply: "Koooi സഹായം നിങ്ങളുടെ ചോദ്യത്തിന് മറുപടി നൽകി. വായിക്കാൻ ടാപ്പ് ചെയ്യുക.",
    tideTitle: "നാളെ മീൻപിടിക്കാൻ നല്ല സമയം 🎣",
    tideBody: "{start} മുതൽ {end} വരെ: വേലി തിരിയുന്നു, കാറ്റും തിരയും ശാന്തം.",
    gearTitle1: "ഒരു ഉപകരണ പരിപാലനം ശ്രദ്ധിക്കണം",
    gearTitleN: "{count} ഉപകരണ പരിപാലനങ്ങൾ ശ്രദ്ധിക്കണം",
    gearLine: "{gear}-ലെ ലൈൻ",
    eventTitle: "{club}: നാളെ ഇവന്റ്",
    eventBody: "{time}-ന് തുടങ്ങും.",
    eventFallback: "ഒരു ക്ലബ് ഇവന്റ് നാളെ തുടങ്ങും.",
    advisoryDanger: "സുരക്ഷാ മുന്നറിയിപ്പ്",
    advisoryCaution: "സുരക്ഷാ അറിയിപ്പ്",
    advisoryFallback: "നിങ്ങളുടെ ജില്ലയ്ക്ക് ഒരു പുതിയ അറിയിപ്പുണ്ട്.",
  },
  hi: {
    app: "Koooi",
    comment: "किसी ने आपकी पोस्ट पर टिप्पणी की।",
    like1: "किसी ने आपकी पोस्ट लाइक की।",
    likeN: "{count} लोगों ने आपकी पोस्ट लाइक की।",
    follow: "किसी ने आपको फ़ॉलो करना शुरू किया।",
    removed: "एक मॉडरेटर ने आपकी पोस्ट की गई सामग्री हटा दी। कारण देखने या अपील करने के लिए टैप करें।",
    appealUpheld: "आपकी अपील की समीक्षा हुई। हटाना बरकरार है।",
    appealOverturned: "आपकी अपील स्वीकार हुई। आपकी पोस्ट फिर से दिख रही है।",
    ticketReply: "Koooi सहायता ने आपके सवाल का जवाब दिया। पढ़ने के लिए टैप करें।",
    tideTitle: "कल मछली पकड़ने का अच्छा समय 🎣",
    tideBody: "{start} से {end} तक: ज्वार पलटता है और हवा व लहरें शांत रहती हैं।",
    gearTitle1: "गियर का 1 काम ध्यान माँगता है",
    gearTitleN: "गियर के {count} काम ध्यान माँगते हैं",
    gearLine: "{gear} की लाइन",
    eventTitle: "{club}: कल इवेंट",
    eventBody: "{time} बजे शुरू।",
    eventFallback: "क्लब का एक इवेंट कल शुरू होगा।",
    advisoryDanger: "सुरक्षा चेतावनी",
    advisoryCaution: "सुरक्षा सूचना",
    advisoryFallback: "आपके ज़िले के लिए एक नई सूचना है।",
  },
  ar: {
    app: "Koooi",
    comment: "علّق أحدهم على منشورك.",
    like1: "أعجب أحدهم بمنشورك.",
    likeN: "أعجب {count} أشخاص بمنشورك.",
    follow: "بدأ أحدهم بمتابعتك.",
    removed: "أزال مشرف شيئًا نشرته. اضغط لمعرفة السبب أو للطعن.",
    appealUpheld: "تمت مراجعة طعنك. تبقى الإزالة.",
    appealOverturned: "قُبل طعنك. منشورك مرئي مجددًا.",
    ticketReply: "رد دعم Koooi على سؤالك. اضغط لقراءته.",
    tideTitle: "وقت جيد للصيد غدًا 🎣",
    tideBody: "من {start} إلى {end}: يتغيّر المد بينما تبقى الرياح والأمواج هادئة.",
    gearTitle1: "مهمة واحدة للمعدات تحتاج إلى اهتمام",
    gearTitleN: "{count} مهام للمعدات تحتاج إلى اهتمام",
    gearLine: "خيط {gear}",
    eventTitle: "{club}: فعالية غدًا",
    eventBody: "تبدأ الساعة {time}.",
    eventFallback: "تبدأ فعالية للنادي غدًا.",
    advisoryDanger: "تحذير سلامة",
    advisoryCaution: "تنبيه سلامة",
    advisoryFallback: "هناك تنبيه جديد لمنطقتك.",
  },
};

const fill = (template: string, values: Record<string, string | number>) =>
  template.replace(/\{(\w+)\}/g, (_, k: string) => String(values[k] ?? ""));

const str = (v: unknown) => (typeof v === "string" ? v : "");

export function pushText(n: PushInput): { title: string; body: string } {
  const s = STRINGS[(n.locale in STRINGS ? n.locale : "ml") as Locale];
  const p = n.payload ?? {};
  switch (n.kind) {
    case "comment":
      return { title: s.app, body: s.comment };
    case "like":
      return { title: s.app, body: n.count > 1 ? fill(s.likeN, { count: n.count }) : s.like1 };
    case "follow":
      return { title: s.app, body: s.follow };
    case "removed":
      return { title: s.app, body: s.removed };
    case "appeal_upheld":
      return { title: s.app, body: s.appealUpheld };
    case "appeal_overturned":
      return { title: s.app, body: s.appealOverturned };
    case "ticket_reply":
      return { title: s.app, body: s.ticketReply };
    case "tide_window":
      return { title: s.tideTitle, body: fill(s.tideBody, { start: str(p.start), end: str(p.end) }) };
    case "gear_due": {
      const count = typeof p.count === "number" ? p.count : 1;
      const items = Array.isArray(p.items) ? p.items as { gear?: unknown; task?: unknown }[] : [];
      const names = items.map((i) => str(i.task) || fill(s.gearLine, { gear: str(i.gear) }));
      return {
        title: count === 1 ? s.gearTitle1 : fill(s.gearTitleN, { count }),
        body: names.join(", ") + (count > names.length ? " …" : ""),
      };
    }
    case "event_tomorrow":
      return n.subject
        ? { title: fill(s.eventTitle, { club: n.subject }), body: fill(s.eventBody, { time: str(p.time) }) }
        : { title: s.app, body: s.eventFallback };
    case "advisory":
      return {
        title: p.severity === "danger" ? s.advisoryDanger : s.advisoryCaution,
        body: n.subject || s.advisoryFallback,
      };
    default:
      return { title: s.app, body: "" };
  }
}
