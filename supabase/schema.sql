
-- Run this in Supabase SQL Editor.
create extension if not exists pgcrypto;

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 2 and 120),
  description text not null default '',
  price numeric(10,2) not null check (price >= 0),
  original_price numeric(10,2) not null default 0 check (original_price >= 0),
  category text not null,
  image_url text,
  stock integer not null default 0 check (stock >= 0),
  active boolean not null default true,
  is_sample boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  customer_name text not null check (char_length(customer_name) between 2 and 80),
  phone text not null check (phone ~ '^[6-9][0-9]{9}$'),
  pickup_date date not null,
  pickup_time text not null,
  notes text check (notes is null or char_length(notes) <= 300),
  items jsonb not null check (jsonb_typeof(items) = 'array' and jsonb_array_length(items) between 1 and 50),
  total_amount numeric(10,2) not null check (total_amount >= 0),
  status text not null default 'Pending' check (status in ('Pending','Confirmed','Ready for Pickup','Completed','Cancelled')),
  created_at timestamptz not null default now()
);

alter table public.products enable row level security;
alter table public.orders enable row level security;

create policy "Public can read active products"
on public.products for select
using (active = true or auth.uid() is not null);

create policy "Admin can insert products"
on public.products for insert to authenticated
with check ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

create policy "Admin can update products"
on public.products for update to authenticated
using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin')
with check ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

create policy "Admin can delete products"
on public.products for delete to authenticated
using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

create policy "Anyone can submit pickup orders"
on public.orders for insert to anon, authenticated
with check (
  char_length(customer_name) between 2 and 80
  and phone ~ '^[6-9][0-9]{9}$'
  and pickup_date >= current_date
  and status = 'Pending'
);

create policy "Admin can read orders"
on public.orders for select to authenticated
using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

create policy "Admin can update orders"
on public.orders for update to authenticated
using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin')
with check ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

insert into public.products
(name,description,price,original_price,category,stock,is_sample)
values
('Aashirvaad Atta 5kg','Whole wheat flour for everyday rotis.',265,299,'Atta, Rice & Dal',20,true),
('India Gate Basmati Rice 1kg','Aromatic long-grain basmati rice.',145,170,'Atta, Rice & Dal',18,true),
('Toor Dal 1kg','Everyday pigeon pea dal.',165,190,'Atta, Rice & Dal',15,true),
('Fortune Sunflower Oil 1L','Refined sunflower cooking oil.',145,165,'Grocery & Staples',22,true),
('Parle-G Biscuits','Classic glucose biscuits family pack.',20,25,'Snacks & Biscuits',50,true),
('Tata Tea Gold 250g','Rich and refreshing tea blend.',145,160,'Cold Drinks & Beverages',14,true),
('Amul Butter 100g','Delicious table butter.',60,62,'Dairy Products',16,true),
('Dove Soap 100g','Gentle daily cleansing bar.',58,65,'Personal Care',19,true),
('Vim Dishwash Bar','Powerful dish cleaning bar.',25,30,'Household Cleaning',24,true),
('Fresh Apples 1kg','Seasonal fruit. Sample listing.',140,160,'Fruits & Vegetables',10,true)
on conflict do nothing;


-- Customer order status lookup: reveals only status for an order when
-- the order UUID and its registered phone number both match.
create or replace function public.get_customer_order_status(
  p_order_id uuid,
  p_phone text
)
returns table (
  id uuid,
  status text,
  created_at timestamptz
)
language sql
security definer
set search_path = public
as $$
  select o.id, o.status::text, o.created_at
  from public.orders as o
  where o.id = p_order_id
    and o.phone = p_phone
  limit 1;
$$;

revoke all on function public.get_customer_order_status(uuid, text) from public;
grant execute on function public.get_customer_order_status(uuid, text) to anon, authenticated;
