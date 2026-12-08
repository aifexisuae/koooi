import type { Metadata } from "next";

import {
  PortalShell,
  Stat,
  WireButton,
  WireField,
  WireSection,
} from "@/components/wireframe";
import { getLocale, getMessages } from "@/i18n/messages";
import { offers, tx } from "@/prototype/data";
import { fmtDate, fmtNumber } from "@/prototype/format";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getMessages();
  return { title: t.portal.merchantTitle };
}

/** Merchant portal wireframe (doc 04 §5): Phase 4B builds it. */
export default async function MerchantPortal() {
  const locale = await getLocale();
  const t = await getMessages();
  const m = t.merchant;
  const n = (v: number) => fmtNumber(locale, v, 0);
  return (
    <PortalShell
      locale={locale}
      t={t}
      title={t.portal.merchantTitle}
      sections={[
        { id: "verification", label: m.verification },
        { id: "dashboard", label: m.dashboard },
        { id: "offers", label: m.offers },
        { id: "redeem", label: m.redeem },
        { id: "staff", label: m.staff },
      ]}
    >
      <WireSection id="verification" title={m.verification}>
        <p>
          <span className="me-2 rounded-full bg-blue-100 px-2 text-sm">
            ✓ {t.wire.approved}
          </span>
          {m.verificationBody}
        </p>
      </WireSection>

      <WireSection id="dashboard" title={m.dashboard}>
        <div className="grid grid-cols-2 gap-3 sm:grid-cols-5">
          <Stat label={m.views} value={n(1240)} />
          <Stat label={m.clicks} value={n(312)} />
          <Stat label={m.claims} value={n(58)} />
          <Stat label={m.redemptions} value={n(41)} />
          <Stat label={m.purchases} value={n(37)} />
        </div>
        <div className="mt-3">
          <WireButton t={t}>{m.exportCsv}</WireButton>
        </div>
      </WireSection>

      <WireSection id="offers" title={m.offers}>
        <ul className="mb-4 flex flex-col gap-2">
          {offers.map((o, i) => (
            <li
              key={o.id}
              className="flex flex-wrap items-center justify-between gap-2 rounded-lg bg-surface p-3"
            >
              <span>{tx(locale, o.title)}</span>
              <span className="text-sm text-muted">
                {i === 0 ? m.active : m.draft} · {fmtDate(locale, o.validUntil)}
              </span>
            </li>
          ))}
        </ul>
        <h3 className="mb-2 font-semibold">{m.newOffer}</h3>
        <div className="grid gap-4 lg:grid-cols-2">
          <div className="flex flex-col gap-3">
            <WireField label={m.titleMl} value="ലീഡർ ലൈനിന് 15% കിഴിവ്" />
            <WireField label={m.titleEn} value="15% off leader line" />
            <WireField label={m.terms} value="One per person" />
            <WireField label={m.validUntil} value="2027-01-31" />
            <label className="flex min-h-12 items-center gap-2">
              <input type="checkbox" disabled className="h-5 w-5" />
              {m.sponsored}
            </label>
            <div className="flex flex-wrap gap-2">
              <WireButton t={t}>{t.wire.save}</WireButton>
              <WireButton t={t} primary>
                {t.wire.publish}
              </WireButton>
            </div>
          </div>
          <div>
            <p className="mb-2 text-sm text-muted">{t.wire.preview}</p>
            <div className="flex flex-col gap-2">
              <div lang="ml" className="rounded-card bg-surface p-4">
                <div className="font-semibold">ലീഡർ ലൈനിന് 15% കിഴിവ്</div>
                <div className="text-sm">കൊച്ചിൻ ടാക്കിൾ ഹൗസ്</div>
              </div>
              <div lang="en" dir="ltr" className="rounded-card bg-surface p-4">
                <div className="font-semibold">15% off leader line</div>
                <div className="text-sm">Cochin Tackle House</div>
              </div>
            </div>
          </div>
        </div>
      </WireSection>

      <WireSection id="redeem" title={m.redeem}>
        <p className="mb-3 text-sm">{m.redeemHelp}</p>
        <div className="flex flex-wrap items-end gap-2">
          <WireField label={m.code} value="KOI-7Q4M" />
          <WireButton t={t}>{m.check}</WireButton>
        </div>
        <div className="mt-3 rounded-lg border-s-4 border-success bg-blue-100 p-3">
          <p className="font-semibold">✓ {m.valid}</p>
          <div className="mt-2 flex flex-wrap items-end gap-2">
            <WireField label={m.amount} value="1,450" />
            <WireButton t={t} primary>
              {m.confirm}
            </WireButton>
          </div>
        </div>
      </WireSection>

      <WireSection id="staff" title={m.staff}>
        <ul className="flex flex-col gap-2">
          {[
            ["Joseph T.", m.owner],
            ["Meera S.", m.counter],
          ].map(([name, role]) => (
            <li
              key={name}
              className="flex flex-wrap items-center justify-between gap-2 rounded-lg bg-surface p-3"
            >
              <span>
                {name} · <span className="text-muted">{role}</span>
              </span>
              {role !== m.owner && <WireButton t={t}>{m.revoke}</WireButton>}
            </li>
          ))}
        </ul>
        <div className="mt-3">
          <WireButton t={t}>{m.invite}</WireButton>
        </div>
      </WireSection>
    </PortalShell>
  );
}
