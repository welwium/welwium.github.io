-- WELWIUM Supabase setup
-- Run this in Supabase Dashboard -> SQL Editor after creating the admin user.

create extension if not exists pgcrypto;

create table if not exists public.admin_users (
  id uuid primary key references auth.users(id) on delete cascade,
  email text unique not null,
  created_at timestamptz not null default now()
);

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  slug text unique not null,
  name text not null,
  category text not null default 'WELWIUM collection',
  eyebrow text not null default 'A new essential',
  description text not null default '',
  detail text not null default '',
  price text not null default 'Price on request',
  image_url text not null default '',
  accent text not null default '#D7B77A',
  specs text[] not null default '{}',
  variants text[] not null default '{}',
  gallery_urls text[] not null default '{}',
  sku text not null default '',
  shipping_note text not null default 'Delivery across Pakistan. Availability confirmed on WhatsApp.',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.site_settings (
  id boolean primary key default true check (id = true),
  whatsapp_number text not null default '923111963331',
  hero_image_url text not null default '',
  hero_eyebrow text not null default 'A new signal from Pakistan',
  hero_heading text not null default 'Technology,|refined.',
  hero_subheading text not null default 'Objects for the moments that matter.\nQuietly intelligent. Beautifully considered.',
  philosophy_heading text not null default 'Less noise.|More signal.',
  philosophy_body text not null default 'WELWIUM is a premium technology house from Pakistan, building the things that sit quietly at the centre of a life well lived.',
  cta_heading text not null default 'Find your next|essential.',
  announcement text not null default 'The first collection is coming soon.',
  updated_at timestamptz not null default now()
);

alter table public.site_settings add column if not exists hero_eyebrow text not null default 'A new signal from Pakistan';
alter table public.site_settings add column if not exists hero_heading text not null default 'Technology,|refined.';
alter table public.site_settings add column if not exists hero_subheading text not null default 'Objects for the moments that matter.\nQuietly intelligent. Beautifully considered.';
alter table public.site_settings add column if not exists philosophy_heading text not null default 'Less noise.|More signal.';
alter table public.site_settings add column if not exists philosophy_body text not null default 'WELWIUM is a premium technology house from Pakistan, building the things that sit quietly at the centre of a life well lived.';
alter table public.site_settings add column if not exists cta_heading text not null default 'Find your next|essential.';
alter table public.site_settings alter column whatsapp_number set default '923111963331';
update public.site_settings set whatsapp_number = '923111963331' where whatsapp_number is null or whatsapp_number = '923111693331';
alter table public.products add column if not exists variants text[] not null default '{}';
alter table public.products add column if not exists gallery_urls text[] not null default '{}';
alter table public.products add column if not exists sku text not null default '';
alter table public.products add column if not exists shipping_note text not null default 'Delivery across Pakistan. Availability confirmed on WhatsApp.';
alter table public.site_settings add column if not exists hero_button_text text not null default 'Explore the system';
alter table public.site_settings add column if not exists philosophy_button_text text not null default 'Our point of view';
alter table public.site_settings add column if not exists collection_button_text text not null default 'View the collection';
alter table public.site_settings add column if not exists cta_button_text text not null default 'View products';
alter table public.site_settings add column if not exists footer_tagline text not null default 'Intelligent technology, refined.\nDesigned in Pakistan. Made for what’s next.';
alter table public.site_settings add column if not exists footer_location text not null default 'Pakistan / Worldwide';
alter table public.site_settings add column if not exists privacy_content text not null default 'WELWIUM respects your privacy. We only use information shared with us to respond to enquiries, process orders, and improve the experience you receive from our studio. We do not sell personal information.';
alter table public.site_settings add column if not exists terms_content text not null default 'By placing an order with WELWIUM, you agree that product availability, pricing, delivery timing, and payment details will be confirmed directly with our team before fulfilment.';
alter table public.site_settings add column if not exists refund_content text not null default 'If an eligible item arrives damaged or materially different from the confirmed order, contact WELWIUM within 48 hours with photographs. Our team will review the request and guide the next step.';
alter table public.site_settings add column if not exists delivery_content text not null default 'We deliver across Pakistan. Delivery timing, charges, and handover details are confirmed for each order through WhatsApp before payment or dispatch.';

insert into public.site_settings (id) values (true) on conflict (id) do nothing;

alter table public.admin_users enable row level security;
alter table public.products enable row level security;
alter table public.site_settings enable row level security;

grant usage on schema public to anon, authenticated;
grant select on public.admin_users to authenticated;
grant select on public.products to anon, authenticated;
grant insert, update, delete on public.products to authenticated;
grant select on public.site_settings to anon, authenticated;
grant insert, update, delete on public.site_settings to authenticated;

drop policy if exists "Public can read products" on public.products;
create policy "Public can read products" on public.products for select to anon, authenticated using (true);

drop policy if exists "Admins can manage products" on public.products;
create policy "Admins can manage products" on public.products for all to authenticated
using (exists (select 1 from public.admin_users where id = auth.uid()))
with check (exists (select 1 from public.admin_users where id = auth.uid()));

drop policy if exists "Public can read settings" on public.site_settings;
create policy "Public can read settings" on public.site_settings for select to anon, authenticated using (true);

drop policy if exists "Admins can manage settings" on public.site_settings;
create policy "Admins can manage settings" on public.site_settings for all to authenticated
using (exists (select 1 from public.admin_users where id = auth.uid()))
with check (exists (select 1 from public.admin_users where id = auth.uid()));

drop policy if exists "Admins can read admin list" on public.admin_users;
create policy "Admins can read admin list" on public.admin_users for select to authenticated using (id = auth.uid());

insert into public.admin_users (id, email)
select id, email from auth.users where email = 'welwium@gmail.com'
on conflict (id) do update set email = excluded.email;

insert into public.products (slug, name, category, eyebrow, description, detail, price, image_url, accent, specs, variants, gallery_urls)
values
('aura','AURA / 01','Ambient intelligence','The quiet signal','A calm, always-ready interface for the spaces you inhabit.','AURA / 01 is the first ambient intelligence object: responsive, unobtrusive, and tuned to the rhythm of your day.','PKR 48,500','/assets/welwium-aura.webp','#D7B77A',array['Ambient field sensing','Onyx glass enclosure','USB-C / wireless ready'],array['Champagne / 128 GB','Onyx / 256 GB'],array['/assets/welwium-aura.webp','/assets/welwium-hero.webp']),
('orbit','ORBIT / 02','Personal systems','Your next essential','A wearable thought companion designed around your attention.','ORBIT / 02 imagines a more intentional relationship with technology — precise, tactile, and personal.','PKR 62,000','/assets/welwium-orbit.webp','#E6A39A',array['Adaptive haptics','Titanium champagne shell','7-day concept battery'],array['Onyx / Standard','Champagne / Studio'],array['/assets/welwium-orbit.webp','/assets/welwium-hero.webp']),
('veil','VEIL / 03','Portable intelligence','Clarity, carried','A tactile screen concept for work that moves with you.','VEIL / 03 imagines a thinner, quieter kind of portable computing.','PKR 118,000','/assets/welwium-veil.webp','#D7B77A',array['Edge-to-edge glass','Focus mode interface','Studio-grade display'],array['13-inch / Onyx','15-inch / Champagne'],array['/assets/welwium-veil.webp','/assets/welwium-hero.webp']),
('node','NODE / 04','Home intelligence','A softer centre','The understated centre of a more considered home.','NODE / 04 makes connected living feel less connected to a screen and more connected to you.','PKR 39,000','/assets/welwium-node.webp','#E6A39A',array['Multi-room awareness','Local-first controls','Silent dawn indicator'],array['Onyx','Dawn'],array['/assets/welwium-node.webp','/assets/welwium-hero.webp']),
('solace','SOLACE / 05','Recovery systems','Rest, reimagined','A future-facing ritual for the moments between everything else.','SOLACE / 05 is a soft interface for breath, light, and the small spaces where your day resets.','PKR 54,500','/assets/welwium-hero.webp','#D7B77A',array['Dawn light therapy','Quiet room sensing','Material-led controls'],array['Onyx / Calm','Champagne / Warm'],array['/assets/welwium-hero.webp','/assets/welwium-aura.webp'])
on conflict (slug) do nothing;

-- Product media storage. The bucket is public for storefront image URLs,
-- while writes remain restricted to the authenticated WELWIUM admin user.
insert into storage.buckets (id, name, public)
values ('site-media', 'site-media', true)
on conflict (id) do update set public = true;

drop policy if exists "Public can read site media" on storage.objects;
create policy "Public can read site media" on storage.objects
for select to public using (bucket_id = 'site-media');

drop policy if exists "Admins can upload site media" on storage.objects;
create policy "Admins can upload site media" on storage.objects
for insert to authenticated
with check (bucket_id = 'site-media' and exists (select 1 from public.admin_users where id = auth.uid()));

drop policy if exists "Admins can update site media" on storage.objects;
create policy "Admins can update site media" on storage.objects
for update to authenticated
using (bucket_id = 'site-media' and exists (select 1 from public.admin_users where id = auth.uid()))
with check (bucket_id = 'site-media' and exists (select 1 from public.admin_users where id = auth.uid()));

drop policy if exists "Admins can delete site media" on storage.objects;
create policy "Admins can delete site media" on storage.objects
for delete to authenticated
using (bucket_id = 'site-media' and exists (select 1 from public.admin_users where id = auth.uid()));

-- Product-area copy and interactive model controls.
alter table public.site_settings add column if not exists collection_eyebrow text not null default 'The first collection';
alter table public.site_settings add column if not exists collection_heading text not null default 'Objects with|intention.';
alter table public.site_settings add column if not exists collection_body text not null default 'We design the future in tactile materials, soft light, and calm interfaces.';
alter table public.site_settings add column if not exists manifesto_eyebrow text not null default '02 / A better relationship';
alter table public.site_settings add column if not exists manifesto_heading text not null default 'Made to recede|into your|life.';
alter table public.site_settings add column if not exists manifesto_one_title text not null default 'Material first';
alter table public.site_settings add column if not exists manifesto_one_body text not null default 'Technology should invite touch. We begin with how a thing feels before deciding what it does.';
alter table public.site_settings add column if not exists manifesto_two_title text not null default 'Quietly capable';
alter table public.site_settings add column if not exists manifesto_two_body text not null default 'The best interface is often the one that knows when to get out of your way.';
alter table public.site_settings add column if not exists manifesto_three_title text not null default 'Rooted here';
alter table public.site_settings add column if not exists manifesto_three_body text not null default 'From Pakistan to everywhere, our perspective is local, warm, and entirely forward.';
alter table public.site_settings add column if not exists products_eyebrow text not null default 'The collection / 2026';
alter table public.site_settings add column if not exists products_heading text not null default 'Objects with|intention.';
alter table public.site_settings add column if not exists products_body text not null default 'Five starting points for a more considered relationship with technology. The collection will evolve as we do.';
alter table public.site_settings add column if not exists product_card_button_text text not null default 'Check it out';
alter table public.site_settings add column if not exists order_button_text text not null default 'Order now';
alter table public.site_settings add column if not exists model_eyebrow text not null default 'Interactive material study';
alter table public.site_settings add column if not exists model_hint text not null default 'Drag to orbit · scroll to zoom';

insert into public.products (slug, name, category, eyebrow, description, detail, price, image_url, accent, specs, variants, gallery_urls)
values ('chronos', 'CHRONO / 06', 'Wearable intelligence', 'Time, tuned', 'A considered watch object with a quiet digital pulse.', 'CHRONO / 06 is WELWIUM’s first wearable study: a tactile timepiece rendered in onyx, champagne metal, and a calm, responsive face.', 'PKR 74,500', '/assets/welwium-hero.webp', '#D7B77A', array['Interactive 3D study', 'Onyx case / champagne bezel', 'Adaptive haptic concept'], array['Onyx / Champagne', 'Dawn / Onyx'], array['/assets/welwium-hero.webp', '/assets/welwium-aura.webp', '/assets/welwium-orbit.webp'])
on conflict (slug) do update set name = excluded.name, category = excluded.category, eyebrow = excluded.eyebrow, description = excluded.description, detail = excluded.detail, price = excluded.price, specs = excluded.specs, variants = excluded.variants, gallery_urls = excluded.gallery_urls, updated_at = now();

-- Ensure the deployed PostgREST schema sees collection_button_text and all new fields.
notify pgrst, 'reload schema';
