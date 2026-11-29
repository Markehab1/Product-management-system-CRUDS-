-- CRUDS database setup
-- Paste this whole file into Supabase > SQL Editor and press "Run".

-- 1) The products table
create table if not exists public.products (
  id          bigint generated always as identity primary key,
  user_id     uuid not null default auth.uid() references auth.users (id) on delete cascade,
  title       text not null check (char_length(trim(title)) between 1 and 200),
  price       numeric(12, 2) not null check (price >= 0),
  taxes       numeric(12, 2) not null default 0 check (taxes >= 0),
  ads         numeric(12, 2) not null default 0 check (ads >= 0),
  discount    numeric(12, 2) not null default 0 check (discount >= 0),
  count       integer not null default 1 check (count between 1 and 1000),
  category    text not null check (char_length(trim(category)) between 1 and 100),
  created_at  timestamptz not null default now(),
  constraint discount_not_bigger check (discount <= price + taxes + ads)
);

-- Makes "get my products" fast
create index if not exists products_user_id_idx on public.products (user_id);

-- Let logged-in users reach the table through the API.
-- (The security rules below still decide which rows each user can touch.)
grant select, insert, update, delete on public.products to authenticated;
revoke all on public.products from anon;

-- 2) Row Level Security: every user can only see and change their own products
alter table public.products enable row level security;

drop policy if exists "Users can read their own products" on public.products;
create policy "Users can read their own products"
  on public.products for select
  to authenticated
  using (auth.uid() = user_id);

drop policy if exists "Users can add their own products" on public.products;
create policy "Users can add their own products"
  on public.products for insert
  to authenticated
  with check (auth.uid() = user_id);

drop policy if exists "Users can update their own products" on public.products;
create policy "Users can update their own products"
  on public.products for update
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "Users can delete their own products" on public.products;
create policy "Users can delete their own products"
  on public.products for delete
  to authenticated
  using (auth.uid() = user_id);
