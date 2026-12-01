-- Maskani property submissions
-- Apply this migration to the Supabase project before accepting property submissions.

create table if not exists public.properties (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text not null,
  location text not null,
  property_type text not null,
  rent_kes integer not null check (rent_kes > 0),
  bedrooms integer not null default 0 check (bedrooms >= 0),
  bathrooms integer null check (bathrooms is null or bathrooms >= 0),
  images jsonb not null default '[]'::jsonb,
  advertiser_name text not null,
  advertiser_phone text not null,
  advertiser_email text null,
  advertiser_role text not null,
  status text not null default 'pending' check (status in ('pending', 'approved', 'rejected')),
  created_at timestamptz not null default now()
);

alter table public.properties enable row level security;

-- Public visitors may submit a listing for review, but cannot read or modify listings.
drop policy if exists "Public can submit pending properties" on public.properties;
create policy "Public can submit pending properties"
  on public.properties
  for insert
  to anon, authenticated
  with check (status = 'pending');

grant insert on public.properties to anon, authenticated;
