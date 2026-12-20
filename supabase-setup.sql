-- StoryNest founding-member waitlist
-- Run this entire script in Supabase SQL Editor.

create extension if not exists pgcrypto;

create table if not exists public.paperhugs_waitlist (
  id uuid primary key default gen_random_uuid(),
  first_name text not null check (char_length(first_name) between 1 and 60),
  email text not null unique,
  country text not null,
  created_at timestamptz not null default now()
);

alter table public.paperhugs_waitlist add column if not exists country text;
update public.paperhugs_waitlist set country = 'United States' where country is null;
alter table public.paperhugs_waitlist alter column country set not null;

do $$
begin
  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public'
      and table_name = 'paperhugs_waitlist'
      and column_name = 'us_state'
  ) then
    alter table public.paperhugs_waitlist alter column us_state drop not null;
  end if;
end;
$$;

alter table public.paperhugs_waitlist enable row level security;
-- No public table policies are created. Access is through server-side functions
-- using the Supabase service-role key, which must never be exposed in the browser.

drop function if exists public.register_paperhugs_waitlist(text, text, text);

create function public.register_paperhugs_waitlist(
  p_name text,
  p_email text,
  p_country text
) returns json
language plpgsql
security definer
set search_path = public
as $$
declare
  v_position integer;
begin
  if p_name is null or length(trim(p_name)) not between 1 and 60
     or p_email is null or length(trim(p_email)) > 254
     or p_country is null or length(trim(p_country)) not between 1 and 80 then
    raise exception 'Invalid registration details';
  end if;

  if exists (select 1 from public.paperhugs_waitlist where email = lower(trim(p_email))) then
    raise exception 'Duplicate email';
  end if;

  -- Serialize capacity checks to avoid two simultaneous signups exceeding 100.
  perform pg_advisory_xact_lock(918273645);
  select count(*) + 1 into v_position from public.paperhugs_waitlist;
  if v_position > 100 then
    raise exception 'Waitlist full';
  end if;

  insert into public.paperhugs_waitlist(first_name, email, country)
  values (trim(p_name), lower(trim(p_email)), trim(p_country));

  return json_build_object('position', v_position);
end;
$$;

create or replace function public.paperhugs_waitlist_count()
returns integer
language sql
security definer
set search_path = public
as $$
  select count(*)::integer from public.paperhugs_waitlist;
$$;

revoke all on function public.register_paperhugs_waitlist(text,text,text) from public, anon, authenticated;
revoke all on function public.paperhugs_waitlist_count() from public, anon, authenticated;
grant execute on function public.register_paperhugs_waitlist(text,text,text) to service_role;
grant execute on function public.paperhugs_waitlist_count() to service_role;
