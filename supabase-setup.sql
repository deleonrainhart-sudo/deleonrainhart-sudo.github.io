-- Rainhart portfolio CMS: run this in Supabase SQL Editor.
-- 1) Create one admin user in Supabase Authentication first.
-- 2) Replace YOUR_AUTH_USER_UUID below with that user's Auth UID.
-- 3) Never put a service_role key in browser code.

create table if not exists public.site_content (
  id integer primary key check (id = 1),
  content jsonb not null,
  updated_at timestamptz not null default now()
);

alter table public.site_content enable row level security;

-- Public visitors can read the portfolio content.
drop policy if exists "Public can read site content" on public.site_content;
create policy "Public can read site content"
on public.site_content for select
to anon, authenticated
using (true);

-- Only the explicitly designated admin UID can insert/update/delete.
drop policy if exists "Admin can manage site content" on public.site_content;
create policy "Admin can manage site content"
on public.site_content for all
to authenticated
using (auth.uid() = 'YOUR_AUTH_USER_UUID'::uuid)
with check (auth.uid() = 'YOUR_AUTH_USER_UUID'::uuid);

insert into public.site_content (id, content)
values (1, '{"profile":{"name":"Rainhart"},"projects":[],"stack":[]}'::jsonb)
on conflict (id) do nothing;

-- Create a Storage bucket named portfolio-images in the Supabase Dashboard.
-- Then add these Storage policies (replace the UUID):
-- SELECT: bucket_id = 'portfolio-images' (public read)
-- INSERT/UPDATE/DELETE: bucket_id = 'portfolio-images'
--   AND auth.uid() = 'YOUR_AUTH_USER_UUID'::uuid
