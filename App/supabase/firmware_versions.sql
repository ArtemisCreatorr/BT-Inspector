-- Firmware catalog for BT Inspector.
-- Run this in the SQL editor of a Supabase project, then put the project URL and the
-- anon key into App/config.json (see config.example.json).

create table if not exists public.firmware_versions (
  id             bigint generated always as identity primary key,
  manufacturer   text not null,          -- provider id: xiaomi, kz, microsoft
  model          text not null,          -- model key, or '*' for all models
  latest_version text not null,
  release_date   date,
  release_notes  text,
  download_url   text,
  updated_at     timestamptz not null default now(),
  unique (manufacturer, model)
);

-- The app only reads the catalog with the public anon key.
alter table public.firmware_versions enable row level security;

drop policy if exists "Firmware catalog is readable by everyone" on public.firmware_versions;
create policy "Firmware catalog is readable by everyone"
  on public.firmware_versions for select
  to anon, authenticated
  using (true);

-- Example rows. Keep latest_version in sync with the manufacturers' release notes;
-- the model keys are the ones the providers in lib/firmware/providers compute.
insert into public.firmware_versions
  (manufacturer, model, latest_version, release_date, release_notes, download_url)
values
  ('microsoft', 'xbox-wireless-controller', '5.23.6.0', '2026-10-01',
   'Update via the Xbox Accessories app.', 'https://support.xbox.com/help/hardware-network/controller/update-xbox-wireless-controller'),
  ('microsoft', 'xbox-elite-controller-2', '5.23.6.0', '2026-10-01',
   'Update via the Xbox Accessories app.', 'https://support.xbox.com/help/hardware-network/controller/update-xbox-wireless-controller'),
  ('xiaomi', 'mi-smart-band-8', '2.3.92', '2026-09-15',
   'Update via the Mi Fitness app.', null),
  ('xiaomi', 'xiaomi-smart-band-9', '2.1.50', '2026-09-15',
   'Update via the Mi Fitness app.', null),
  ('xiaomi', 'redmi-watch-4', '1.1.20', '2026-08-20',
   'Update via the Mi Fitness app.', null),
  ('kz', 'az09', '1.2.0', '2026-06-01',
   'Update via the KZ app.', null),
  ('kz', 'az15', '1.1.0', '2026-06-01',
   'Update via the KZ app.', null)
on conflict (manufacturer, model) do update
  set latest_version = excluded.latest_version,
      release_date   = excluded.release_date,
      release_notes  = excluded.release_notes,
      download_url   = excluded.download_url,
      updated_at     = now();
