# Supabase Setup Guide

## Step 1: Create Project

1. Go to [supabase.com](https://supabase.com)
2. Create a new project
3. Choose a region closest to Pakistan (e.g., Mumbai or Singapore)
4. Set a strong database password
5. Wait for project to initialize

## Step 2: Get Credentials

Go to **Settings → API**:

- **Project URL** → `SUPABASE_URL`
- **anon public key** → `SUPABASE_ANON_KEY` (for Flutter, not used in current setup)
- **service_role key** → `SUPABASE_SERVICE_ROLE_KEY` (for backend only)

## Step 3: Run Schema SQL

1. Go to **SQL Editor** in Supabase Dashboard
2. Click **New Query**
3. Copy the entire content of `database/schema.sql`
4. Paste and click **Run**
5. Verify all 8 tables were created

## Step 4: Verify Tables

Go to **Table Editor** and check these tables exist:
- `home_chefs`
- `menu_items`
- `customer_requests`
- `chef_matches`
- `bookings`
- `whatsapp_logs`
- `ratings`
- `agent_logs`

## Step 5: Disable RLS (For Hackathon)

For hackathon speed, disable Row Level Security:

```sql
ALTER TABLE home_chefs DISABLE ROW LEVEL SECURITY;
ALTER TABLE menu_items DISABLE ROW LEVEL SECURITY;
ALTER TABLE customer_requests DISABLE ROW LEVEL SECURITY;
ALTER TABLE chef_matches DISABLE ROW LEVEL SECURITY;
ALTER TABLE bookings DISABLE ROW LEVEL SECURITY;
ALTER TABLE whatsapp_logs DISABLE ROW LEVEL SECURITY;
ALTER TABLE ratings DISABLE ROW LEVEL SECURITY;
ALTER TABLE agent_logs DISABLE ROW LEVEL SECURITY;
```

> ⚠️ This is for hackathon/demo only. Enable RLS for production.

## Step 6: Update Backend .env

```env
SUPABASE_URL=https://your-project-id.supabase.co
SUPABASE_SERVICE_ROLE_KEY=your_service_role_key_here
```

## Important Notes

- **Never expose `SUPABASE_SERVICE_ROLE_KEY` in Flutter or frontend code**
- The database starts **empty** — chefs are created through the registration flow
- No seed data should be inserted manually
