create table public.attendees (
  id             uuid primary key default gen_random_uuid(),
  name           text not null check (char_length(name) between 1 and 80),
  people_count   int  not null default 1 check (people_count between 1 and 20),
  wigilia        boolean not null default false,
  swieta         boolean not null default false,
  brings_wigilia text check (char_length(brings_wigilia) <= 300),
  brings_swieta  text check (char_length(brings_swieta) <= 300),
  note           text check (char_length(note) <= 300),
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now(),
  constraint at_least_one_day check (wigilia or swieta)
);

alter table public.attendees enable row level security;

-- Rodzina bez logowania: rola anon może wszystko na tej jednej tabeli.
create policy "anon select" on public.attendees for select to anon using (true);
create policy "anon insert" on public.attendees for insert to anon with check (true);
create policy "anon update" on public.attendees for update to anon using (true) with check (true);
create policy "anon delete" on public.attendees for delete to anon using (true);
