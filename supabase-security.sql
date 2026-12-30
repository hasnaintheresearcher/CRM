-- SimpliEd CRM — lock the database to signed-in users only
-- Run this in Supabase → SQL Editor AFTER every admin can sign in with email + password.
-- Once applied, the Admin PIN fallback can no longer load data (PIN users are not signed in to Supabase).
--
-- What it does: turns on Row Level Security for every CRM table and allows read/write
-- only for authenticated users. Anyone holding just the public (anon) key gets nothing.

do $$
declare t text;
begin
  foreach t in array array['prospects','meetings','meeting_notes','onboarding','journal',
                           'jrn_todos','update_requests','acct_data','settings']
  loop
    if exists (select 1 from information_schema.tables where table_schema='public' and table_name=t) then
      execute format('alter table public.%I enable row level security', t);
      execute format('drop policy if exists "crm_authenticated_all" on public.%I', t);
      execute format('create policy "crm_authenticated_all" on public.%I for all to authenticated using (true) with check (true)', t);
      execute format('drop policy if exists "crm_anon_none" on public.%I', t);
    end if;
  end loop;
end $$;

-- Check: every row below should show rowsecurity = true
select tablename, rowsecurity from pg_tables
where schemaname='public'
  and tablename in ('prospects','meetings','meeting_notes','onboarding','journal','jrn_todos','update_requests','acct_data','settings');

-- To undo (re-open the tables), run:
-- do $$ declare t text; begin foreach t in array array['prospects','meetings','meeting_notes','onboarding','journal','jrn_todos','update_requests','acct_data','settings']
-- loop execute format('alter table public.%I disable row level security', t); end loop; end $$;
