-- MCCI Connect — "thin cloud catalog" migration
-- ---------------------------------------------------------------------------
-- The app stores NOTHING personal in the cloud. Supabase now holds only two
-- small, public-readable tables so that the sermon links + the current
-- livestream link the admin posts reach every member's phone:
--
--   * public.sermons     — one row per sermon (links only, no media files)
--   * public.app_config  — single row: current Facebook Live URL + status
--
-- Members read with the anon key (public SELECT). Admin writes go through
-- SECURITY DEFINER functions gated by a shared admin key that the church
-- keeps private and types once into the app's hidden Admin area.
--
-- >>> BEFORE RUNNING: replace 'CHANGE_ME_ADMIN_KEY' below with a long random
--     string, and give that same string to whoever manages the app. <<<
-- ---------------------------------------------------------------------------

-- 1. Tables --------------------------------------------------------------------
create table if not exists public.sermons (
    id             uuid primary key default gen_random_uuid(),
    title          text not null,
    speaker        text,
    served_on      date,
    scripture      text,
    description    text,
    audio_url      text,
    video_url      text,
    thumbnail_url  text,
    duration_label text,
    created_at     timestamptz not null default now(),
    updated_at     timestamptz not null default now()
);

create index if not exists idx_sermons_served_on on public.sermons (served_on desc);

create table if not exists public.app_config (
    id           int primary key default 1,
    live_url     text,
    live_status  text not null default 'offline',   -- offline | live | scheduled
    live_title   text,
    next_service timestamptz,
    updated_at   timestamptz not null default now(),
    constraint app_config_singleton check (id = 1)
);

insert into public.app_config (id) values (1) on conflict (id) do nothing;

-- 2. RLS: public read, no direct write ---------------------------------------
alter table public.sermons enable row level security;
alter table public.app_config enable row level security;

drop policy if exists sermons_public_read on public.sermons;
create policy sermons_public_read on public.sermons
    for select to anon, authenticated using (true);

drop policy if exists app_config_public_read on public.app_config;
create policy app_config_public_read on public.app_config
    for select to anon, authenticated using (true);

-- 3. Admin-gated write functions -------------------------------------------
create or replace function public._mcci_admin_ok(key text)
returns boolean language sql immutable as $$
    select key = 'CHANGE_ME_ADMIN_KEY'
$$;

create or replace function public.admin_upsert_sermon(p jsonb, key text)
returns public.sermons
language plpgsql security definer set search_path = public as $$
declare row public.sermons;
begin
    if not public._mcci_admin_ok(key) then
        raise exception 'unauthorized';
    end if;
    insert into public.sermons as s (
        id, title, speaker, served_on, scripture, description,
        audio_url, video_url, thumbnail_url, duration_label)
    values (
        coalesce(nullif(p->>'id','')::uuid, gen_random_uuid()),
        p->>'title', p->>'speaker', nullif(p->>'served_on','')::date,
        p->>'scripture', p->>'description', p->>'audio_url', p->>'video_url',
        p->>'thumbnail_url', p->>'duration_label')
    on conflict (id) do update set
        title = excluded.title, speaker = excluded.speaker,
        served_on = excluded.served_on, scripture = excluded.scripture,
        description = excluded.description, audio_url = excluded.audio_url,
        video_url = excluded.video_url, thumbnail_url = excluded.thumbnail_url,
        duration_label = excluded.duration_label, updated_at = now()
    returning * into row;
    return row;
end $$;

create or replace function public.admin_delete_sermon(sermon_id uuid, key text)
returns void
language plpgsql security definer set search_path = public as $$
begin
    if not public._mcci_admin_ok(key) then
        raise exception 'unauthorized';
    end if;
    delete from public.sermons where id = sermon_id;
end $$;

create or replace function public.admin_set_live(p jsonb, key text)
returns public.app_config
language plpgsql security definer set search_path = public as $$
declare row public.app_config;
begin
    if not public._mcci_admin_ok(key) then
        raise exception 'unauthorized';
    end if;
    update public.app_config set
        live_url = coalesce(p->>'live_url', live_url),
        live_status = coalesce(p->>'live_status', live_status),
        live_title = coalesce(p->>'live_title', live_title),
        next_service = coalesce(nullif(p->>'next_service','')::timestamptz, next_service),
        updated_at = now()
    where id = 1
    returning * into row;
    return row;
end $$;

grant execute on function public.admin_upsert_sermon(jsonb, text) to anon, authenticated;
grant execute on function public.admin_delete_sermon(uuid, text)  to anon, authenticated;
grant execute on function public.admin_set_live(jsonb, text)      to anon, authenticated;

-- 4. (optional) drop the now-unused personal-data tables from the old schema.
--    Commented out — run manually once you are sure nothing else needs them.
-- drop table if exists public.chat_messages cascade;
-- drop table if exists public.donations cascade;
-- drop table if exists public.prayer_requests cascade;
-- drop table if exists public.user_activities cascade;
