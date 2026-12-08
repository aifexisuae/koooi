import type { Locale } from "@/i18n/config";
import type { Messages } from "@/i18n/messages";
import { Card } from "@/components/ui";
import type { FeedPost } from "@/lib/community";
import { fill, fmtDate } from "@/prototype/format";

/** One community post: public snapshot fields only (FR-08). */
export function PostCard({
  post: p,
  locale,
  t,
  link = false,
}: {
  post: FeedPost;
  locale: Locale;
  t: Messages;
  link?: boolean;
}) {
  const c = t.communityPage;
  const num = new Intl.NumberFormat(locale, {
    maximumFractionDigits: 2,
    numberingSystem: "latn",
  });
  const author = p.author_name ?? c.anonymous;
  const facts = [
    p.weight_g ? `${num.format(p.weight_g / 1000)} kg` : null,
    p.length_mm ? `${num.format(p.length_mm / 10)} cm` : null,
    p.released ? c.released : null,
  ].filter(Boolean);
  return (
    <Card>
      <div className="flex items-center gap-3">
        <span
          aria-hidden="true"
          className="flex h-10 w-10 items-center justify-center rounded-full bg-aqua-100 font-bold"
        >
          {author[0]}
        </span>
        <div>
          <div className="font-semibold">{author}</div>
          <div className="text-sm text-muted">
            {p.district_name}
            {p.water_type && (
              <>
                {" "}
                ·{" "}
                {(t.water as Record<string, string>)[p.water_type] ??
                  p.water_type}
              </>
            )}{" "}
            · {fmtDate(locale, p.created_at)}
          </div>
        </div>
      </div>
      {p.species_name && (
        <p className="mt-3 font-semibold">
          {p.species_slug ? (
            <a
              href={`/${locale}/species/${p.species_slug}`}
              className="underline"
            >
              {p.species_name}
            </a>
          ) : (
            p.species_name
          )}
          {facts.length > 0 && (
            <span className="font-normal text-muted">
              {" "}
              · {facts.join(" · ")}
            </span>
          )}
        </p>
      )}
      {p.photoUrls.length > 0 && (
        <div className="mt-3 grid grid-cols-2 gap-2">
          {p.photoUrls.map((u) => (
            // Signed, short-lived links to re-encoded copies; next/image would cache them.
            // eslint-disable-next-line @next/next/no-img-element
            <img
              key={u}
              src={u}
              alt={p.species_name ?? c.photoAlt}
              className="w-full rounded-card object-cover"
              loading="lazy"
            />
          ))}
        </div>
      )}
      {p.body && <p className="mt-3 whitespace-pre-line">{p.body}</p>}
      <p className="mt-3 flex flex-wrap items-center gap-3 text-sm text-muted">
        <span>♡ {fill(c.reactions, { count: p.likes })}</span>
        <span>💬 {fill(c.comments, { count: p.comments })}</span>
        {link && (
          <a
            href={`/${locale}/community/${p.id}`}
            className="min-h-11 py-3 font-semibold text-ink underline"
          >
            {c.open}
          </a>
        )}
      </p>
    </Card>
  );
}
