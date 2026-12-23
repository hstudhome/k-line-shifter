create table public.farm_state (
  user_id uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  sets jsonb not null default '[]',
  geo jsonb,
  img jsonb,
  updated_at timestamptz not null default now()
);
create table public.farm_state_history (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  sets jsonb not null,
  saved_at timestamptz not null
);
create index farm_state_history_user on public.farm_state_history (user_id, id desc);

alter table public.farm_state enable row level security;
alter table public.farm_state_history enable row level security;
revoke all on public.farm_state, public.farm_state_history from anon, authenticated;
grant select, insert, update on public.farm_state to authenticated;
grant select on public.farm_state_history to authenticated;

create policy "own read" on public.farm_state for select to authenticated using (user_id = (select auth.uid()));
create policy "own insert" on public.farm_state for insert to authenticated with check (user_id = (select auth.uid()));
create policy "own update" on public.farm_state for update to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "own history read" on public.farm_state_history for select to authenticated using (user_id = (select auth.uid()));

create schema if not exists private;
create function private.stamp_farm_state() returns trigger language plpgsql security definer set search_path = '' as $$
begin
  new.updated_at := clock_timestamp();
  if tg_op = 'UPDATE' and old.sets is distinct from new.sets then
    insert into public.farm_state_history (user_id, sets, saved_at) values (old.user_id, old.sets, old.updated_at);
    delete from public.farm_state_history where user_id = old.user_id and id not in
      (select id from public.farm_state_history where user_id = old.user_id order by id desc limit 100);
  end if;
  return new;
end $$;
create trigger stamp_farm_state before insert or update on public.farm_state
  for each row execute function private.stamp_farm_state();
