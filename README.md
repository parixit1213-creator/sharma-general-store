# Sharma General Store — Cloudflare Pages + Supabase

A mobile-first grocery storefront with local cart persistence, WhatsApp order requests, Supabase-backed online pickup orders, and an authenticated admin panel.

## Free-tier deployment outline

1. Create a Supabase project on its free plan.
2. Open **SQL Editor** and run `supabase/schema.sql`.
3. In **Authentication → Users**, create the store owner's login. Give that user `app_metadata.role = "admin"` using a trusted server-side/admin workflow (never the browser). The SQL policies use this claim to authorize admin operations.
4. Copy the Supabase Project URL and anon/publishable key into `config.js`. These are public client settings; never paste the `service_role` key into this website.
5. Edit `config.js` and WhatsApp is preconfigured as `918580489601`. Add the store's phone (if different), address, map URL and opening hours before launch. Do not invent these details.
6. Push the project files to a GitHub repository.
7. In Cloudflare Dashboard, create a **Pages** project connected to that repository. Framework preset: **None**; build command: leave blank; output directory: `/` (repository root). Deploy.
8. Open `https://YOUR-PROJECT.pages.dev` and test the customer flow. Admin is at `/admin.html`.

## Features

- Responsive storefront and product categories.
- Search, category filter, sorting and sample inventory.
- Cart saved in browser localStorage.
- WhatsApp order message builder; opens WhatsApp only after the customer clicks the WhatsApp button.
- Online order submission writes to Supabase `orders`; confirmation appears only after Supabase returns a saved order ID.
- Customer order history automatically refreshes saved order statuses every 30 seconds through a restricted Supabase RPC that requires both the order UUID and matching phone number. No public read access to the orders table is granted.
- Admin sign-in through Supabase Auth; products and orders are managed under RLS policies.
- Pickup-only checkout. No delivery option and no payment gateway.
- Owner-editable contact details in `config.js`.

## Important production notes

- The bundled catalogue is sample data and must be replaced/verified by the store owner. It is explicitly labelled as sample/demo data.
- `config.js` contains only the public anon key. Do not add Supabase `service_role`, database passwords, or other secrets there.
- To enable admin CRUD, the signed-in owner's Supabase JWT must contain `app_metadata.role = "admin"`. Set this from a trusted administrative environment; never allow public signup or client-side role assignment. Sign out/in after changing claims.
- Public order insertion is intentionally enabled for guest checkout. Customers cannot read orders through the supplied RLS policies. For a higher-assurance production setup, move order creation behind a Cloudflare Pages Function using server-side secret bindings, add CAPTCHA/rate limiting, server-verified product prices and stock checks, and avoid trusting client-calculated totals.
- This starter's public order insert stores the submitted cart snapshot. It does not reserve stock, take payments, or guarantee product availability. The store must confirm each order.
- Product images can be added using trusted HTTPS image URLs in the admin panel. Upload storage is not configured in this free starter.
- Cloudflare and Supabase free plans have quotas and terms that may change. The project does not require a paid subscription for basic use, but custom domains, over-quota usage, or optional services may cost money.
- Privacy Policy and Terms are starter templates. Have the owner review them and add actual business contact details before launch.

## Local preview

Serve the folder with any static file server. Example:

```bash
python -m http.server 8000
```

Then open `http://localhost:8000`.

## Smoke test checklist

- Browse products, search and filter.
- Add products; refresh and verify cart remains.
- Change quantities and remove items.
- Configure WhatsApp number; test message link.
- Configure Supabase URL/key; submit a test online order and confirm it appears in Supabase.
- Sign in at `/admin.html` with the admin user; verify product edits and order status changes.
- Test on a phone-sized viewport.


### Enable automatic customer order-status updates on an existing Supabase project

If the database was already initialized before this feature was added, run `supabase/order-status-lookup.sql` once in Supabase Dashboard → SQL Editor. New installations get the same function automatically from the updated `supabase/schema.sql`. After that one-time database setup, the customer site checks saved orders every 30 seconds and reflects all admin status changes automatically. Customer order history remains stored in the same browser/device where the order was placed.
