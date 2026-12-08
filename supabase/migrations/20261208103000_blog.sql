-- S6-05 Blog CMS (FR-16). Curators write articles in up to four languages
-- (English required), submit them for review, and a different curator
-- publishes them (four eyes). Anyone reads published articles in their
-- language with English fallback. Bodies are plain text (paragraphs split
-- by blank lines); clients never render HTML from them. Tables stay
-- closed; everything goes through the functions below.

create table public.articles (
  id            uuid primary key default gen_random_uuid(),
  slug          text not null unique check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$' and char_length(slug) <= 80),
  topic         text not null default 'guide' check (topic in ('guide', 'species', 'safety', 'conservation', 'news')),
  state         text not null default 'draft' check (state in ('draft', 'review', 'published', 'archived')),
  edited_by     uuid references auth.users (id) on delete set null,
  published_by  uuid references auth.users (id) on delete set null,
  published_at  timestamptz,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  check ((state = 'published') = (published_at is not null))
);

create index articles_published on public.articles (published_at desc) where state = 'published';

create table public.article_translations (
  article_id  uuid not null references public.articles (id) on delete cascade,
  locale      text not null check (locale in ('ml', 'en', 'hi', 'ar')),
  title       text not null check (char_length(btrim(title)) between 3 and 140),
  summary     text check (summary is null or char_length(summary) <= 300),
  body        text not null check (char_length(btrim(body)) between 20 and 20000),
  primary key (article_id, locale)
);

alter table public.articles enable row level security;
alter table public.article_translations enable row level security;

-- Published articles, newest first, in a language with English fallback.
create or replace function public.list_articles(p_locale text default 'en', p_topic text default null, p_limit integer default 50)
returns table (slug text, topic text, title text, summary text, locale text, published_at timestamptz)
language sql
stable
security definer
set search_path = ''
as $$
  select a.slug, a.topic, coalesce(t.title, en.title), coalesce(t.summary, en.summary),
         case when t.article_id is null then 'en' else t.locale end, a.published_at
    from public.articles a
    join public.article_translations en on en.article_id = a.id and en.locale = 'en'
    left join public.article_translations t on t.article_id = a.id and t.locale = p_locale
   where a.state = 'published'
     and (p_topic is null or a.topic = p_topic)
   order by a.published_at desc
   limit least(greatest(coalesce(p_limit, 50), 1), 100);
$$;

-- One published article, with the languages it is written in.
create or replace function public.get_article(p_slug text, p_locale text default 'en')
returns table (slug text, topic text, title text, summary text, body text, locale text,
               languages text[], published_at timestamptz, updated_at timestamptz)
language sql
stable
security definer
set search_path = ''
as $$
  select a.slug, a.topic, coalesce(t.title, en.title), coalesce(t.summary, en.summary),
         coalesce(t.body, en.body), case when t.article_id is null then 'en' else t.locale end,
         (select array_agg(x.locale order by x.locale) from public.article_translations x where x.article_id = a.id),
         a.published_at, a.updated_at
    from public.articles a
    join public.article_translations en on en.article_id = a.id and en.locale = 'en'
    left join public.article_translations t on t.article_id = a.id and t.locale = p_locale
   where a.state = 'published' and a.slug = p_slug;
$$;

-- Create or edit a draft. p_texts: {"en": {"title", "summary", "body"}, "ml": {...}}.
-- A published article goes back to draft when edited (it leaves the site
-- until it is reviewed again).
create or replace function public.admin_save_article(p_slug text, p_topic text, p_texts jsonb, p_reason text)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_staff('curator', p_reason);
  v_id uuid;
  v_locale text;
begin
  if jsonb_typeof(p_texts -> 'en') is distinct from 'object'
     or coalesce(btrim(p_texts -> 'en' ->> 'title'), '') = ''
     or coalesce(btrim(p_texts -> 'en' ->> 'body'), '') = '' then
    raise exception 'an English title and body are required' using errcode = '22023';
  end if;
  insert into public.articles (slug, topic, edited_by)
  values (p_slug, p_topic, v_uid)
  on conflict (slug) do update
    set topic = excluded.topic, edited_by = v_uid, state = 'draft',
        published_at = null, published_by = null, updated_at = now()
  returning id into v_id;
  delete from public.article_translations where article_id = v_id;
  for v_locale in select unnest(array['ml', 'en', 'hi', 'ar']) loop
    if coalesce(btrim(p_texts -> v_locale ->> 'title'), '') <> ''
       and coalesce(btrim(p_texts -> v_locale ->> 'body'), '') <> '' then
      insert into public.article_translations (article_id, locale, title, summary, body)
      values (v_id, v_locale, btrim(p_texts -> v_locale ->> 'title'),
              nullif(btrim(p_texts -> v_locale ->> 'summary'), ''),
              btrim(p_texts -> v_locale ->> 'body'));
    end if;
  end loop;
  perform private.write_audit('article.save', 'article', v_id::text, p_reason, null,
    jsonb_build_object('slug', p_slug, 'languages',
      (select array_agg(locale) from public.article_translations where article_id = v_id)));
  return v_id;
end;
$$;

-- Move an article through the workflow:
--   submit    draft -> review (any curator)
--   publish   review -> published (a curator other than the last editor)
--   reject    review -> draft
--   archive   any -> archived (leaves the site)
create or replace function public.admin_article_transition(p_slug text, p_action text, p_reason text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_staff('curator', p_reason);
  v_article public.articles;
begin
  select * into v_article from public.articles where slug = p_slug for update;
  if v_article.id is null then
    raise exception 'article not found' using errcode = 'P0002';
  end if;
  if p_action = 'submit' and v_article.state = 'draft' then
    update public.articles set state = 'review', updated_at = now() where id = v_article.id;
  elsif p_action = 'publish' and v_article.state = 'review' then
    if v_article.edited_by = v_uid then
      raise exception 'a different curator must publish this article' using errcode = '42501';
    end if;
    update public.articles
       set state = 'published', published_at = now(), published_by = v_uid, updated_at = now()
     where id = v_article.id;
  elsif p_action = 'reject' and v_article.state = 'review' then
    update public.articles set state = 'draft', updated_at = now() where id = v_article.id;
  elsif p_action = 'archive' then
    update public.articles
       set state = 'archived', published_at = null, updated_at = now()
     where id = v_article.id;
  else
    raise exception 'cannot % an article in state %', p_action, v_article.state using errcode = '22023';
  end if;
  perform private.write_audit('article.' || p_action, 'article', v_article.id::text, p_reason,
    jsonb_build_object('state', v_article.state), null);
end;
$$;

-- Every article for the admin app, with its texts.
create or replace function public.admin_list_articles(p_reason text default 'article list review')
returns table (slug text, topic text, state text, title text, languages text[], texts jsonb,
               edited_by_me boolean, updated_at timestamptz, published_at timestamptz)
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_staff('curator', p_reason);
begin
  return query
  select a.slug, a.topic, a.state, en.title,
         (select array_agg(x.locale order by x.locale) from public.article_translations x where x.article_id = a.id),
         (select jsonb_object_agg(x.locale, jsonb_build_object('title', x.title, 'summary', x.summary, 'body', x.body))
            from public.article_translations x where x.article_id = a.id),
         a.edited_by is not distinct from v_uid, a.updated_at, a.published_at
    from public.articles a
    join public.article_translations en on en.article_id = a.id and en.locale = 'en'
   order by case a.state when 'review' then 0 when 'draft' then 1 when 'published' then 2 else 3 end,
            a.updated_at desc
   limit 200;
end;
$$;

revoke all on function public.list_articles(text, text, integer) from public;
revoke all on function public.get_article(text, text) from public;
revoke all on function public.admin_save_article(text, text, jsonb, text) from public, anon;
revoke all on function public.admin_article_transition(text, text, text) from public, anon;
revoke all on function public.admin_list_articles(text) from public, anon;
grant execute on function public.list_articles(text, text, integer) to anon, authenticated;
grant execute on function public.get_article(text, text) to anon, authenticated;
grant execute on function public.admin_save_article(text, text, jsonb, text) to authenticated;
grant execute on function public.admin_article_transition(text, text, text) to authenticated;
grant execute on function public.admin_list_articles(text) to authenticated;
