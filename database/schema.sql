-- ============================================
-- PROJECT KHANAY KA SCENE
-- Supabase PostgreSQL Schema
-- ============================================

-- Enable UUID generation
create extension if not exists "uuid-ossp";

-- ============================================
-- 1. HOME CHEFS
-- ============================================
create table if not exists home_chefs (
    id uuid primary key default uuid_generate_v4(),
    name text not null,
    phone text unique not null,
    location text not null,
    service_area text,
    food_categories text[] default '{}',
    recurring_type text[] default '{}',
    monthly_plan_price integer,
    delivery_available boolean default true,
    daily_capacity integer default 10,
    available boolean default true,
    average_rating float default 0,
    rating_count integer default 0,
    created_at timestamp with time zone default now()
);

-- ============================================
-- 2. MENU ITEMS
-- ============================================
create table if not exists menu_items (
    id uuid primary key default uuid_generate_v4(),
    chef_id uuid not null references home_chefs(id) on delete cascade,
    item_name text not null,
    price integer not null,
    category text,
    available boolean default true,
    created_at timestamp with time zone default now()
);

create index idx_menu_items_chef on menu_items(chef_id);
create index idx_menu_items_name on menu_items(lower(item_name));

-- ============================================
-- 3. CUSTOMER REQUESTS
-- ============================================
create table if not exists customer_requests (
    id uuid primary key default uuid_generate_v4(),
    customer_name text not null,
    customer_phone text,
    request_type text not null check (request_type in ('one_day', 'monthly')),
    meal text,
    location text not null,
    date text,
    time text,
    budget integer,
    preferences text[] default '{}',
    status text default 'pending',
    created_at timestamp with time zone default now()
);

-- ============================================
-- 4. CHEF MATCHES
-- ============================================
create table if not exists chef_matches (
    id uuid primary key default uuid_generate_v4(),
    request_id uuid not null references customer_requests(id) on delete cascade,
    chef_id uuid not null references home_chefs(id) on delete cascade,
    match_score float default 0,
    match_reason text,
    status text default 'shortlisted',
    created_at timestamp with time zone default now()
);

create index idx_chef_matches_request on chef_matches(request_id);
create index idx_chef_matches_chef on chef_matches(chef_id);

-- ============================================
-- 5. BOOKINGS
-- ============================================
create table if not exists bookings (
    id uuid primary key default uuid_generate_v4(),
    request_id uuid not null references customer_requests(id) on delete cascade,
    chef_id uuid not null references home_chefs(id) on delete cascade,
    booking_type text not null check (booking_type in ('one_day', 'monthly')),
    price integer,
    status text default 'pending',
    created_at timestamp with time zone default now(),
    confirmed_at timestamp with time zone
);

create index idx_bookings_request on bookings(request_id);
create index idx_bookings_chef on bookings(chef_id);

-- ============================================
-- 6. WHATSAPP LOGS
-- ============================================
create table if not exists whatsapp_logs (
    id uuid primary key default uuid_generate_v4(),
    booking_id uuid references bookings(id) on delete cascade,
    chef_id uuid references home_chefs(id) on delete cascade,
    message text,
    direction text not null check (direction in ('outgoing', 'incoming')),
    response text,
    created_at timestamp with time zone default now()
);

create index idx_whatsapp_logs_booking on whatsapp_logs(booking_id);

-- ============================================
-- 7. RATINGS
-- ============================================
create table if not exists ratings (
    id uuid primary key default uuid_generate_v4(),
    booking_id uuid not null references bookings(id) on delete cascade,
    chef_id uuid not null references home_chefs(id) on delete cascade,
    customer_name text,
    rating_score integer not null check (rating_score between 1 and 5),
    review_text text,
    created_at timestamp with time zone default now()
);

create index idx_ratings_chef on ratings(chef_id);

-- ============================================
-- 8. AGENT LOGS
-- ============================================
create table if not exists agent_logs (
    id uuid primary key default uuid_generate_v4(),
    request_id uuid references customer_requests(id) on delete cascade,
    agent_name text not null,
    input jsonb,
    output jsonb,
    action text,
    created_at timestamp with time zone default now()
);

create index idx_agent_logs_request on agent_logs(request_id);
