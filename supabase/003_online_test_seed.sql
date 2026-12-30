-- Optional sample data for BLOB online testing on Supabase.
-- Run AFTER `001_connection_test.sql` and `002_core_schema.sql`.
-- Safe to re-run (uses `on conflict do nothing`).

insert into public.listings (
  id, channel, crop_name, quantity_quintal, price_per_quintal_paise,
  district, state_name, description, status
) values
  (
    'online-coffee-1', 'toBuyers', 'Arabica Coffee Parchment', 45, 1850000,
    'Hassan', 'Karnataka', 'Freshly washed estate Arabica parchment ready for pickup.', 'active'
  ),
  (
    'online-paddy-1', 'toBuyers', 'Paddy (Sona Masuri)', 120, 230000,
    'Mandya', 'Karnataka', 'Dry, well-cleaned Sona Masuri paddy stored in jute bags.', 'active'
  ),
  (
    'online-chilli-1', 'toBuyers', 'Byadgi Red Chilli', 18, 1620000,
    'Haveri', 'Karnataka', 'Sun-dried Byadgi chillies with deep natural colour.', 'active'
  )
on conflict (id) do nothing;

insert into public.jobs (
  id, title, description, district, wage_paise, workers_needed, status
) values
  (
    'online-job-1', 'Coffee Harvesting Crew',
    'Seasonal Arabica picking. Morning meal provided.',
    'Madikeri', 65000, 6, 'open'
  ),
  (
    'online-job-2', 'Paddy Loading & Bagging',
    'Load 120 quintal paddy bags onto truck at warehouse gate.',
    'Mandya', 55000, 4, 'open'
  )
on conflict (id) do nothing;
