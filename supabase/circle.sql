-- The circle of friends. Run once in the Supabase SQL editor (running it again is harmless).
-- Additive only: four new tables and their functions; nothing that already exists is touched.
--
-- What a friend can see: a chosen name, the day's color, tasks done and planned, whether the 🏁 are done, the streak, how many medals of each kind and the cheers.
-- Never a task's name, a reward or the diary: none of that is stored here.
--
-- Nobody reads these tables directly, not even their own rows: row security is on with no policy and no grant.
-- The only way in is the functions below; each works out who is asking from the session, never from what is sent.

create table if not exists public.circles (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  owner uuid,
  created_at timestamptz not null default now()
);
create table if not exists public.circle_members (
  user_id uuid primary key references auth.users(id) on delete cascade,   -- one circle each
  circle_id uuid not null references public.circles(id) on delete cascade,
  id uuid not null unique default gen_random_uuid(),                       -- what others see in place of user_id
  name text not null,
  lang text not null default 'es',
  joined_at timestamptz not null default now()
);
-- How many medals of each of the seven tiers, lowest first.
alter table public.circle_members add column if not exists medals int[] not null default '{}';
create index if not exists circle_members_circle on public.circle_members(circle_id);
create table if not exists public.circle_days (
  user_id uuid not null references public.circle_members(user_id) on delete cascade,
  day date not null,
  color text not null, done int not null, total int not null, streak int not null,
  at timestamptz not null default now(),
  primary key (user_id, day)
);
-- Whether that day's 🏁 are done; null from an app not reloaded yet.
alter table public.circle_days add column if not exists flag boolean;
-- Cheers, and the notices to send: kind 'purple' (someone's day turned purple) or a cheer.
create table if not exists public.circle_notes (
  from_user uuid not null references public.circle_members(user_id) on delete cascade,
  to_user uuid not null references public.circle_members(user_id) on delete cascade,
  day date not null,
  what text not null check (what in ('purple','cheer')),
  emoji text not null default '',
  at timestamptz not null default now(),
  sent_at timestamptz,
  off boolean not null default false,   -- taken back; kept, so sending it again the same day is not announced twice
  primary key (from_user, to_user, day, what, emoji)
);
-- For a circle set up before several cheers a day were possible.
alter table public.circle_notes add column if not exists off boolean not null default false;
alter table public.circle_notes drop constraint if exists circle_notes_pkey;
alter table public.circle_notes add constraint circle_notes_pkey primary key (from_user, to_user, day, what, emoji);
drop function if exists public.circle_cheer(uuid, text);
create index if not exists circle_notes_to on public.circle_notes(to_user, day);

alter table public.circles enable row level security;
alter table public.circle_members enable row level security;
alter table public.circle_days enable row level security;
alter table public.circle_notes enable row level security;
revoke all on public.circles, public.circle_members, public.circle_days, public.circle_notes from public, anon, authenticated;
grant select, insert, update, delete on public.circles, public.circle_members, public.circle_days, public.circle_notes to service_role;

-- Someone left: an empty circle goes, and one without its owner passes to whoever has been there longest.
create or replace function public.circle_after_leave() returns trigger language plpgsql security definer set search_path = '' as $$
declare nxt uuid;
begin
  select user_id into nxt from public.circle_members where circle_id = old.circle_id order by joined_at, id limit 1;
  if nxt is null then delete from public.circles where id = old.circle_id;
  else update public.circles set owner = nxt where id = old.circle_id and (owner is null or owner = old.user_id); end if;
  return null;
end $$;
drop trigger if exists circle_after_leave on public.circle_members;
create trigger circle_after_leave after delete on public.circle_members for each row execute function public.circle_after_leave();

create or replace function public.circle_name(p text) returns text language sql immutable set search_path = '' as $$
  select left(btrim(regexp_replace(coalesce(p, ''), '[[:cntrl:]]', '', 'g')), 24)
$$;

create or replace function public.circle_state() returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare me public.circle_members; c public.circles;
begin
  if auth.uid() is null then raise exception 'signed-out'; end if;
  select * into me from public.circle_members where user_id = auth.uid();
  if me.user_id is null then return jsonb_build_object('in', false); end if;
  select * into c from public.circles where id = me.circle_id;
  return jsonb_build_object('in', true, 'code', c.code, 'owner', c.owner = me.user_id, 'members', (
    select jsonb_agg(jsonb_build_object('id', m.id, 'me', m.user_id = me.user_id, 'name', m.name,
      'day', d.day, 'color', d.color, 'done', d.done, 'total', d.total, 'flag', d.flag, 'streak', d.streak, 'medals', m.medals,
      'mine', (select coalesce(jsonb_agg(n.emoji), '[]'::jsonb) from public.circle_notes n where n.from_user = me.user_id and n.to_user = m.user_id and n.day = d.day and n.what = 'cheer' and not n.off),
      'cheers', coalesce((select jsonb_agg(jsonb_build_object('name', f.name, 'emoji', n.emoji) order by n.at)
        from public.circle_notes n join public.circle_members f on f.user_id = n.from_user
        where n.to_user = m.user_id and n.day = d.day and n.what = 'cheer' and not n.off), '[]'::jsonb)
      ) order by m.user_id <> me.user_id, m.joined_at, m.id)
    from public.circle_members m
    left join lateral (select * from public.circle_days x where x.user_id = m.user_id and x.day > current_date - 7 order by x.day desc limit 1) d on true
    where m.circle_id = me.circle_id));
end $$;

create or replace function public.circle_create(p_name text, p_lang text default 'es') returns jsonb language plpgsql security definer set search_path = '' as $$
declare cid uuid;
begin
  if auth.uid() is null then raise exception 'signed-out'; end if;
  if public.circle_name(p_name) = '' then raise exception 'no-name'; end if;
  if exists (select 1 from public.circle_members where user_id = auth.uid()) then raise exception 'already'; end if;
  insert into public.circles(code, owner) values (left(replace(gen_random_uuid()::text, '-', ''), 12), auth.uid()) returning id into cid;
  insert into public.circle_members(user_id, circle_id, name, lang) values (auth.uid(), cid, public.circle_name(p_name), case when p_lang = 'en' then 'en' else 'es' end);
  return public.circle_state();
end $$;

create or replace function public.circle_join(p_code text, p_name text, p_lang text default 'es') returns jsonb language plpgsql security definer set search_path = '' as $$
declare cid uuid;
begin
  if auth.uid() is null then raise exception 'signed-out'; end if;
  if public.circle_name(p_name) = '' then raise exception 'no-name'; end if;
  if exists (select 1 from public.circle_members where user_id = auth.uid()) then raise exception 'already'; end if;
  select id into cid from public.circles where code = lower(btrim(p_code)) for update;   -- two at once wait in line for the last place
  if cid is null then raise exception 'no-circle'; end if;
  if (select count(*) from public.circle_members where circle_id = cid) >= 8 then raise exception 'full'; end if;
  insert into public.circle_members(user_id, circle_id, name, lang) values (auth.uid(), cid, public.circle_name(p_name), case when p_lang = 'en' then 'en' else 'es' end);
  return public.circle_state();
end $$;

create or replace function public.circle_rename(p_name text) returns jsonb language plpgsql security definer set search_path = '' as $$
begin
  if public.circle_name(p_name) = '' then raise exception 'no-name'; end if;
  update public.circle_members set name = public.circle_name(p_name) where user_id = auth.uid();
  return public.circle_state();
end $$;

create or replace function public.circle_leave() returns jsonb language plpgsql security definer set search_path = '' as $$
begin
  delete from public.circle_members where user_id = auth.uid();
  return public.circle_state();
end $$;

-- Only the owner. The invite changes too, or the person could walk back in with the old one.
create or replace function public.circle_remove(p_member uuid) returns jsonb language plpgsql security definer set search_path = '' as $$
declare cid uuid;
begin
  select id into cid from public.circles where owner = auth.uid();
  if cid is null then raise exception 'not-owner'; end if;
  delete from public.circle_members where id = p_member and circle_id = cid and user_id <> auth.uid();
  update public.circles set code = left(replace(gen_random_uuid()::text, '-', ''), 12) where id = cid;
  return public.circle_state();
end $$;

-- p_medals and p_flag are optional: an app not reloaded yet does not send them, and what was there stays.
drop function if exists public.circle_share(date, text, int, int, int, text);
drop function if exists public.circle_share(date, text, int, int, int, text, int[]);
create or replace function public.circle_share(p_day date, p_color text, p_done int, p_total int, p_streak int, p_lang text default 'es', p_medals int[] default null, p_flag boolean default null) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare me public.circle_members;
begin
  select * into me from public.circle_members where user_id = auth.uid();
  if me.user_id is null then return jsonb_build_object('in', false); end if;
  if p_day is null or abs(p_day - current_date) > 2 then raise exception 'bad-day'; end if;
  if p_color is null or p_color not in ('purple','green','yellow','red','none') then raise exception 'bad-color'; end if;
  update public.circle_members set lang = case when p_lang = 'en' then 'en' else 'es' end where user_id = me.user_id and lang is distinct from p_lang;
  if p_medals is not null then
    update public.circle_members set medals = (select coalesce(array_agg(least(greatest(coalesce(x.n, 0), 0), 999) order by x.i), '{}') from unnest(p_medals) with ordinality as x(n, i) where x.i <= 7) where user_id = me.user_id;
  end if;
  insert into public.circle_days as cd (user_id, day, color, done, total, streak, flag)
    values (me.user_id, p_day, p_color, least(greatest(coalesce(p_done, 0), 0), 999), least(greatest(coalesce(p_total, 0), 0), 999), least(greatest(coalesce(p_streak, 0), 0), 99999), p_flag)
    on conflict (user_id, day) do update set color = excluded.color, done = excluded.done, total = excluded.total, streak = excluded.streak, flag = coalesce(excluded.flag, cd.flag), at = now();
  if p_color = 'purple' then
    insert into public.circle_notes(from_user, to_user, day, what)
      select me.user_id, m.user_id, p_day, 'purple' from public.circle_members m where m.circle_id = me.circle_id and m.user_id <> me.user_id
      on conflict do nothing;
  end if;
  delete from public.circle_days where user_id = me.user_id and day < current_date - 8;
  delete from public.circle_notes where from_user = me.user_id and day < current_date - 8;
  return public.circle_state();
end $$;

-- Each emoji once a day for each friend, on the day they are showing; p_on false takes that one back, no emoji takes all.
create or replace function public.circle_cheer(p_member uuid, p_emoji text, p_on boolean default true) returns jsonb language plpgsql security definer set search_path = '' as $$
declare me public.circle_members; f public.circle_members; dd date;
begin
  select * into me from public.circle_members where user_id = auth.uid();
  select * into f from public.circle_members where id = p_member and circle_id = me.circle_id and user_id <> me.user_id;
  if f.user_id is null then raise exception 'not-friend'; end if;
  if coalesce(p_emoji, '') not in ('', '💜', '👏', '🔥') then raise exception 'bad-emoji'; end if;
  select max(day) into dd from public.circle_days where user_id = f.user_id and day > current_date - 7;
  if dd is null then raise exception 'no-day'; end if;
  if coalesce(p_emoji, '') = '' or not coalesce(p_on, true) then
    update public.circle_notes set off = true where from_user = me.user_id and to_user = f.user_id and day = dd and what = 'cheer' and (emoji = p_emoji or coalesce(p_emoji, '') = '');
  else insert into public.circle_notes(from_user, to_user, day, what, emoji) values (me.user_id, f.user_id, dd, 'cheer', p_emoji)
    on conflict (from_user, to_user, day, what, emoji) do update set off = false; end if;
  return public.circle_state();
end $$;

-- For the circle-push function alone: takes the notices this person caused and has not sent, once each.
create or replace function public.circle_take_notes(p_user uuid) returns table(to_user uuid, what text, emoji text, name text, lang text, day date)
language sql security definer set search_path = '' as $$
  with t as (update public.circle_notes n set sent_at = now()
    where n.from_user = p_user and n.sent_at is null and not n.off and n.at > now() - interval '1 day' returning n.*)
  select t.to_user, t.what, t.emoji, f.name, m.lang, t.day from t
    join public.circle_members f on f.user_id = t.from_user join public.circle_members m on m.user_id = t.to_user
$$;

revoke execute on function public.circle_after_leave(), public.circle_name(text), public.circle_state(), public.circle_create(text, text), public.circle_join(text, text, text),
  public.circle_rename(text), public.circle_leave(), public.circle_remove(uuid), public.circle_share(date, text, int, int, int, text, int[], boolean), public.circle_cheer(uuid, text, boolean), public.circle_take_notes(uuid)
  from public, anon, authenticated;
grant execute on function public.circle_state(), public.circle_create(text, text), public.circle_join(text, text, text), public.circle_rename(text), public.circle_leave(),
  public.circle_remove(uuid), public.circle_share(date, text, int, int, int, text, int[], boolean), public.circle_cheer(uuid, text, boolean) to authenticated;
grant execute on function public.circle_take_notes(uuid) to service_role;
notify pgrst, 'reload schema';
