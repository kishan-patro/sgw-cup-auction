-- Run in Supabase SQL Editor. Replace the example email below with your actual admin email.
create table if not exists public.auction_state (id integer primary key check(id=1), data jsonb not null, updated_at timestamptz default now());
insert into public.auction_state(id,data) values(1,'{"lots":{},"current":null,"history":[],"version":1}'::jsonb) on conflict(id) do nothing;
create table if not exists public.auction_admins (email text primary key);
insert into public.auction_admins(email) values ('YOUR_EMAIL@example.com') on conflict do nothing;
alter table public.auction_state enable row level security;
alter table public.auction_admins enable row level security;
create policy "Anyone can watch" on public.auction_state for select to anon,authenticated using(true);
create policy "Authorized admins can update" on public.auction_state for update to authenticated using (exists(select 1 from public.auction_admins where lower(email)=lower(auth.jwt()->>'email'))) with check (exists(select 1 from public.auction_admins where lower(email)=lower(auth.jwt()->>'email')));
create policy "Admins can verify own access" on public.auction_admins for select to authenticated using(lower(email)=lower(auth.jwt()->>'email'));
-- Enable Realtime for this table; polling also works as fallback.
alter publication supabase_realtime add table public.auction_state;
