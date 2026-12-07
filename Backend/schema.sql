-- Sahoo Variety Store: run in Supabase SQL Editor.
-- Create the owner in Supabase Authentication first, then insert their UUID into store_admins.
create extension if not exists pgcrypto;
create table if not exists public.store_admins (user_id uuid primary key references auth.users(id) on delete cascade, created_at timestamptz not null default now());
create table if not exists public.products (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
 name text not null check (char_length(name) between 2 and 100), category text not null check (category in ('Agriculture','Daily Needs')),
 description text not null default '', price_paise bigint check (price_paise is null or price_paise >= 0), unit text not null default 'piece',
 image_url text not null default '', available boolean not null default true, featured boolean not null default false,
 created_at timestamptz not null default now(), updated_at timestamptz not null default now());
create table if not exists public.customer_enquiries (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
 name text not null, phone text not null, message text not null, status text not null default 'new' check (status in ('new','contacted','closed')),
 created_at timestamptz not null default now(), updated_at timestamptz not null default now());
create table if not exists public.paddy_enquiries (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
 farmer_name text not null, phone text not null, village text not null, quantity_quintals numeric(12,3) not null check (quantity_quintals > 0),
 rate_paise_per_quintal bigint check (rate_paise_per_quintal is null or rate_paise_per_quintal >= 0),
 estimated_value_paise bigint check (estimated_value_paise is null or estimated_value_paise >= 0),
 final_amount_paise bigint check (final_amount_paise is null or final_amount_paise >= 0), notes text not null default '',
 status text not null default 'new' check (status in ('new','contacted','weighed','paid','closed')),
 created_at timestamptz not null default now(), updated_at timestamptz not null default now());
create table if not exists public.store_settings (
 user_id uuid primary key references auth.users(id) on delete cascade, store_name text not null default 'Sahoo Variety Store',
 tagline text not null default 'Agricultural Products & Daily Necessities', whatsapp_primary text not null default '919437735192',
 whatsapp_secondary text not null default '919439741194', phone_primary text not null default '9437735192', phone_secondary text not null default '9439741194',
 address text not null default '', opening_hours text not null default '', paddy_rate_paise bigint check (paddy_rate_paise is null or paddy_rate_paise >= 0),
 paddy_rate_unit text not null default 'quintal', paddy_rate_note text not null default 'Contact the store to confirm today’s buying rate and quality terms.', updated_at timestamptz not null default now());
create index if not exists products_user_created_idx on public.products(user_id, created_at desc);
create index if not exists customer_enquiries_user_created_idx on public.customer_enquiries(user_id, created_at desc);
create index if not exists paddy_enquiries_user_created_idx on public.paddy_enquiries(user_id, created_at desc);
alter table public.store_admins enable row level security;
alter table public.products enable row level security;
alter table public.customer_enquiries enable row level security;
alter table public.paddy_enquiries enable row level security;
alter table public.store_settings enable row level security;
-- No public table policies: all access is through the validated Node server using the service-role key.
insert into storage.buckets (id,name,public,file_size_limit,allowed_mime_types)
values ('store-products','store-products',true,3145728,array['image/jpeg','image/png','image/webp'])
on conflict (id) do update set public=true,file_size_limit=3145728,allowed_mime_types=array['image/jpeg','image/png','image/webp'];
