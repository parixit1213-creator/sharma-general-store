-- Secure customer order-status lookup.
-- Run this once in Supabase Dashboard -> SQL Editor.
-- Returns only the matching order's ID, status and timestamp.
-- The order ID is a UUID and the supplied phone must match the order record.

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
