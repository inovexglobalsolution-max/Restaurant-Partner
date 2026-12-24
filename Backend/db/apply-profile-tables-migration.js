'use strict';
// Minimal additive migration for the login-path tables:
//   customers     -> profileStore.upsert (`profile.upsert`, Backend/services/profileStore.js)
//   partner_users -> partnerStore (Backend/services/partnerStore.js, partner login)
// Idempotent (`if not exists` everywhere, no drops / no data changes), so it is
// safe to re-run on a project where the tables already exist.
// Dry run by default; pass --apply to execute via the Supabase Management API.
require('dotenv').config({ path: require('path').join(__dirname, '..', '.env') });

const token = process.env.SUPABASE_ACCESS_TOKEN;
const ref = process.env.SUPABASE_PROJECT_REF || (() => { try { return new URL(process.env.SUPABASE_URL || '').hostname.split('.')[0]; } catch { return ''; } })() || 'guvonlbsalrthuqmdtsz';
const APPLY = process.argv.includes('--apply');

const DDL = `
-- customers: profile upserts key on customer_id (must be PK/unique).
create table if not exists customers (
  customer_id text primary key,
  name text,
  email text,
  phone text,
  default_address_id text,
  food_preference_enabled boolean not null default false,
  food_preference text,
  premium_member boolean not null default false,
  premium_joined_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table customers add column if not exists profile_image_url text;
alter table customers add column if not exists account_status text not null default 'active';
alter table customers add column if not exists email_verified_at timestamptz;
alter table customers add column if not exists phone_verified_at timestamptz;
do $$
begin
  if not exists (
    select 1 from information_schema.key_column_usage
    where table_schema = 'public' and table_name = 'customers' and column_name = 'customer_id'
      and constraint_name in (
        select constraint_name from information_schema.table_constraints
        where table_schema = 'public' and table_name = 'customers'
          and constraint_type in ('PRIMARY KEY', 'UNIQUE')
      )
  ) then
    alter table customers add constraint customers_customer_id_key unique (customer_id);
  end if;
exception when duplicate_object then null;
end $$;
alter table customers enable row level security;

-- partner_users: restaurant partner login (partnerStore COLUMNS).
create table if not exists partner_users (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  email text not null unique,
  restaurant_name text not null default '',
  phone text not null default '',
  city text not null default '',
  profile jsonb not null default '{}'::jsonb,
  email_verified_at timestamptz,
  status text not null default 'active' check (status in ('active', 'disabled')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table partner_users add column if not exists profile jsonb not null default '{}'::jsonb;
alter table partner_users add column if not exists email_verified_at timestamptz;
create index if not exists idx_partner_users_email on partner_users (email);
alter table partner_users enable row level security;
`;

async function q(query) {
  const res = await fetch(`https://api.supabase.com/v1/projects/${ref}/database/query`, {
    method: 'POST',
    headers: { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({ query }),
  });
  const text = await res.text();
  let json;
  try { json = JSON.parse(text); } catch (_) { json = text; }
  if (!res.ok) throw new Error(`HTTP ${res.status}: ${text.slice(0, 500)}`);
  return json;
}

async function main() {
  if (!token || !token.startsWith('sbp_')) {
    console.error('SUPABASE_ACCESS_TOKEN missing/invalid');
    process.exit(1);
  }
  console.log('project ref:', ref);

  const tables = await q(
    "select table_name from information_schema.tables where table_schema='public' and table_name in ('customers','partner_users') order by table_name",
  );
  const names = Array.isArray(tables) ? tables.map((t) => t.table_name) : [];
  console.log('existing tables:', names.length ? names.join(', ') : '(none)');

  if (!APPLY) {
    console.log('--- DDL to apply ---');
    console.log(DDL);
    console.log('--- end DDL ---');
    console.log('DRY RUN: no changes made. Re-run with --apply to execute.');
    return;
  }

  await q(DDL);
  await q("notify pgrst, 'reload schema';");
  console.log('APPLIED + PostgREST schema reloaded.');

  const cols = await q(
    "select table_name, string_agg(column_name, ', ' order by ordinal_position) as columns from information_schema.columns where table_schema='public' and table_name in ('customers','partner_users') group by table_name order by table_name",
  );
  for (const r of cols) console.log(`${r.table_name} columns:`, r.columns);
  const counts = await q('select (select count(*)::int from customers) as customers, (select count(*)::int from partner_users) as partner_users');
  console.log('row counts:', JSON.stringify(counts[0]));
}

main().catch((e) => { console.error('FAILED:', e.message); process.exit(1); });
