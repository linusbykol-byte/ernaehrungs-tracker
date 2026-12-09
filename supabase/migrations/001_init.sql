-- Ernährungs-Tracker: Tabellen für den Abgleich zwischen Geräten
-- Jede Tabelle speichert die Datensätze der App als JSON, pro Nutzer getrennt.
-- Konflikte: der zuletzt geänderte Stand gewinnt (client_ts in Millisekunden).
-- Gelöschte Datensätze bleiben als „deleted = true“ stehen, damit andere Geräte
-- die Löschung mitbekommen.

create or replace function public.tracker_touch()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  -- Älterer Stand darf einen neueren nicht überschreiben
  if tg_op = 'UPDATE' and new.client_ts < old.client_ts then
    return old;
  end if;
  new.updated_at := clock_timestamp();
  return new;
end;
$$;

do $$
declare
  t text;
begin
  foreach t in array array['foods', 'entries', 'templates', 'weights', 'settings'] loop
    execute format($f$
      create table if not exists public.%1$I (
        user_id    uuid        not null default auth.uid() references auth.users (id) on delete cascade,
        id         text        not null,
        data       jsonb,
        deleted    boolean     not null default false,
        client_ts  bigint      not null default 0,
        updated_at timestamptz not null default clock_timestamp(),
        primary key (user_id, id)
      );
      create index if not exists %1$s_user_updated_idx on public.%1$I (user_id, updated_at);
      alter table public.%1$I enable row level security;

      drop policy if exists "eigene Daten lesen" on public.%1$I;
      drop policy if exists "eigene Daten anlegen" on public.%1$I;
      drop policy if exists "eigene Daten ändern" on public.%1$I;
      create policy "eigene Daten lesen" on public.%1$I
        for select to authenticated using ((select auth.uid()) = user_id);
      create policy "eigene Daten anlegen" on public.%1$I
        for insert to authenticated with check ((select auth.uid()) = user_id);
      create policy "eigene Daten ändern" on public.%1$I
        for update to authenticated using ((select auth.uid()) = user_id)
        with check ((select auth.uid()) = user_id);

      drop trigger if exists %1$s_touch on public.%1$I;
      create trigger %1$s_touch before insert or update on public.%1$I
        for each row execute function public.tracker_touch();
    $f$, t);

    -- Live-Abgleich: Änderungen sofort an andere Geräte senden
    if not exists (
      select 1 from pg_publication_tables
      where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = t
    ) then
      execute format('alter publication supabase_realtime add table public.%I', t);
    end if;
  end loop;
end;
$$;

-- Einträge nach Datum abfragbar machen (für spätere Auswertungen direkt in der Datenbank)
create index if not exists entries_user_date_idx on public.entries (user_id, (data ->> 'date'));
