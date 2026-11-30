-- Keep-alive endpoint for the scheduled GitHub Action (.github/workflows/keep-alive.yml).
-- Free-tier projects are paused after about a week without activity. The Action calls
-- this function twice a week so the database sees real traffic.
--
-- It reads no table and returns a constant, so exposing it to `anon` (the publishable
-- key alone, no login) reveals nothing about the pins or the members.

create or replace function public.keep_alive()
returns integer
language sql
stable
set search_path = ''
as $$ select 1 $$;

revoke all on function public.keep_alive() from public;
grant execute on function public.keep_alive() to anon, authenticated;
