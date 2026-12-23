-- Run this entire script in Supabase: SQL Editor -> New query -> Run.
-- This stores answer keys on the server and calculates scores server-side.

create table if not exists public.scores (
  id bigint generated always as identity primary key,
  username text not null,
  username_key text generated always as (lower(btrim(username))) stored,
  score integer not null check (score between 0 and 100),
  correct_count integer not null check (correct_count between 0 and 20),
  submitted_at timestamptz not null default now(),
  constraint scores_username_key_unique unique (username_key)
);

alter table public.scores enable row level security;

drop policy if exists "Public can read leaderboard" on public.scores;
create policy "Public can read leaderboard"
on public.scores for select to anon, authenticated using (true);

revoke insert, update, delete on public.scores from anon, authenticated;
grant select on public.scores to anon, authenticated;

create or replace function public.submit_attempt(p_username text, p_answers jsonb)
returns table(score integer, correct_count integer, submitted_at timestamptz)
language plpgsql
security definer
set search_path = public
as $$
declare
  answer_key integer[] := array[1,2,2,1,2,1,0,3,1,1,0,2,1,1,1,1,1,2,1,2];
  n integer;
  correct integer := 0;
  i integer;
begin
  if p_username is null or length(btrim(p_username)) < 2 or length(btrim(p_username)) > 24 then
    raise exception 'Username must be 2 to 24 characters.';
  end if;
  if p_answers is null or jsonb_typeof(p_answers) <> 'array' or jsonb_array_length(p_answers) <> 20 then
    raise exception 'Exactly 20 answers are required.';
  end if;
  for i in 1..20 loop
    if (p_answers->>(i-1)) !~ '^[0-3]$' then
      raise exception 'Invalid answer format.';
    end if;
    if (p_answers->>(i-1))::integer = answer_key[i] then
      correct := correct + 1;
    end if;
  end loop;

  return query
  insert into public.scores(username, score, correct_count)
  values (btrim(p_username), correct * 5, correct)
  returning scores.score, scores.correct_count, scores.submitted_at;
exception
  when unique_violation then
    raise exception 'This GC username has already submitted an attempt.';
end;
$$;

revoke all on function public.submit_attempt(text, jsonb) from public;
grant execute on function public.submit_attempt(text, jsonb) to anon, authenticated;
