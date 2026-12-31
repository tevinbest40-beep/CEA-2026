-- CEA 2026 genuine community voting schema
-- Run this entire script in Supabase Dashboard > SQL Editor.
-- Opening figures are intentionally NOT inserted into the votes table.

create table if not exists public.cea_votes (
  id bigint generated always as identity primary key,
  nominee_id text not null check (nominee_id in (
    'void-whisper', 'sonhei', 'cavalca-edits', 'lfc-demi', 'desire-aep'
  )),
  voter_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  constraint cea_one_vote_per_account unique (voter_id)
);

alter table public.cea_votes enable row level security;

-- No direct table reads or writes are granted to visitors.
revoke all on table public.cea_votes from anon, authenticated;

-- Return aggregate counts only; never expose voter identities.
create or replace function public.cea_vote_totals()
returns table(nominee_id text, vote_count bigint)
language sql
security definer
set search_path = ''
as $$
  select n.nominee_id, count(v.id)::bigint as vote_count
  from (values
    ('void-whisper'), ('sonhei'), ('cavalca-edits'), ('lfc-demi'), ('desire-aep')
  ) as n(nominee_id)
  left join public.cea_votes v on v.nominee_id = n.nominee_id
  group by n.nominee_id
  order by n.nominee_id;
$$;

-- Return only the signed-in user's own nominee choice.
create or replace function public.cea_my_vote()
returns text
language sql
security definer
set search_path = ''
as $$
  select nominee_id from public.cea_votes
  where voter_id = (select auth.uid())
  limit 1;
$$;

-- One vote per authenticated account. The unique constraint is the final guard.
create or replace function public.cea_cast_vote(p_nominee_id text)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := (select auth.uid());
begin
  if v_user_id is null then
    raise exception 'You must sign in before voting.';
  end if;

  if p_nominee_id not in (
    'void-whisper', 'sonhei', 'cavalca-edits', 'lfc-demi', 'desire-aep'
  ) then
    raise exception 'Invalid nominee.';
  end if;

  insert into public.cea_votes (nominee_id, voter_id)
  values (p_nominee_id, v_user_id);

  return p_nominee_id;
exception
  when unique_violation then
    raise exception 'This account has already voted.';
end;
$$;

revoke all on function public.cea_vote_totals() from public;
revoke all on function public.cea_my_vote() from public;
revoke all on function public.cea_cast_vote(text) from public;
grant execute on function public.cea_vote_totals() to anon, authenticated;
grant execute on function public.cea_my_vote() to authenticated;
grant execute on function public.cea_cast_vote(text) to authenticated;
