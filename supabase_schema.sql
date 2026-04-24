-- Profiles Table
create table public.profiles (
  id uuid not null,
  full_name text null,
  avatar_url text null,
  college_id uuid null,
  rating double precision null default 5.0,
  listings_count integer null default 0,
  earned_total numeric null default 0,
  updated_at timestamp with time zone null default now(),
  constraint profiles_pkey primary key (id),
  constraint profiles_college_id_fkey foreign KEY (college_id) references colleges (id),
  constraint profiles_id_fkey foreign KEY (id) references auth.users (id) on delete CASCADE
) TABLESPACE pg_default;

-- Products Table
create table public.products (
  id uuid not null default extensions.uuid_generate_v4 (),
  seller_id uuid not null,
  college_id uuid not null,
  title text not null,
  description text null,
  price numeric not null,
  category public.product_category not null,
  condition text not null,
  image_urls text[] not null,
  is_sold boolean null default false,
  created_at timestamp with time zone null default now(),
  constraint products_pkey primary key (id),
  constraint products_college_id_fkey foreign KEY (college_id) references colleges (id),
  constraint products_seller_id_fkey foreign KEY (seller_id) references profiles (id) on delete CASCADE
) TABLESPACE pg_default;

-- Messages Table
create table public.messages (
  id uuid not null default extensions.uuid_generate_v4 (),
  conversation_id uuid null,
  sender_id uuid null,
  content text not null,
  created_at timestamp with time zone null default now(),
  constraint messages_pkey primary key (id),
  constraint messages_conversation_id_fkey foreign KEY (conversation_id) references conversations (id) on delete CASCADE,
  constraint messages_sender_id_fkey foreign KEY (sender_id) references profiles (id)
) TABLESPACE pg_default;

-- Conversations Table
create table public.conversations (
  id uuid not null default extensions.uuid_generate_v4 (),
  product_id uuid null,
  buyer_id uuid null,
  seller_id uuid null,
  last_message text null,
  updated_at timestamp with time zone null default now(),
  constraint conversations_pkey primary key (id),
  constraint conversations_buyer_id_fkey foreign KEY (buyer_id) references profiles (id),
  constraint conversations_product_id_fkey foreign KEY (product_id) references products (id) on delete CASCADE,
  constraint conversations_seller_id_fkey foreign KEY (seller_id) references profiles (id)
) TABLESPACE pg_default;

-- Colleges Table
create table public.colleges (
  id uuid not null default extensions.uuid_generate_v4 (),
  name text not null,
  domain text not null,
  city text not null default 'Nagpur'::text,
  created_at timestamp with time zone null default now(),
  constraint colleges_pkey primary key (id),
  constraint colleges_domain_key unique (domain)
) TABLESPACE pg_default;
