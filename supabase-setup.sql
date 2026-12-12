-- Appointment Reminder: online storage setup for Supabase
-- Paste all of this into Supabase > SQL Editor > New query, then press Run.
--
-- How access works (no login):
-- Each list has a secret 12-character list code made on the first device.
-- The web page can only reach appointments through the three functions below,
-- and each function needs the list code. The table itself is closed to the public.

create table if not exists public.appointments (
  id         text primary key,
  list_code  text not null check (char_length(list_code) = 12),
  name       text not null check (char_length(name) between 1 and 60),
  date       date not null,
  time       time not null,
  location   text not null default '' check (char_length(location) <= 80),
  note       text not null default '' check (char_length(note) <= 140),
  created_at timestamptz not null default now()
);

create index if not exists appointments_list_code_idx on public.appointments (list_code);

-- Close the table: row level security on, no policies, no direct access.
alter table public.appointments enable row level security;
revoke all on public.appointments from anon, authenticated;

-- Read one list
create or replace function public.get_appointments(p_code text)
returns table (id text, name text, date date, "time" time, location text, note text)
language sql
security definer
set search_path = public
as $$
  select a.id, a.name, a.date, a.time, a.location, a.note
  from public.appointments a
  where a.list_code = p_code and char_length(p_code) = 12
  order by a.date, a.time;
$$;

-- Add one appointment (safe to retry: the same id is never saved twice)
create or replace function public.add_appointment(
  p_code text, p_id text, p_name text, p_date date, p_time time,
  p_location text, p_note text)
returns void
language sql
security definer
set search_path = public
as $$
  insert into public.appointments (id, list_code, name, date, time, location, note)
  values (p_id, p_code, p_name, p_date, p_time, coalesce(p_location, ''), coalesce(p_note, ''))
  on conflict (id) do nothing;
$$;

-- Delete one appointment (only from the list whose code is given)
create or replace function public.delete_appointment(p_code text, p_id text)
returns void
language sql
security definer
set search_path = public
as $$
  delete from public.appointments where id = p_id and list_code = p_code;
$$;

revoke all on function public.get_appointments(text) from public;
revoke all on function public.add_appointment(text, text, text, date, time, text, text) from public;
revoke all on function public.delete_appointment(text, text) from public;
grant execute on function public.get_appointments(text) to anon;
grant execute on function public.add_appointment(text, text, text, date, time, text, text) to anon;
grant execute on function public.delete_appointment(text, text) to anon;
