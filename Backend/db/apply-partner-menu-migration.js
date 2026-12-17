'use strict';
// Additive-only migration: creates partner_menu_items if it does not exist.
// Touches nothing else. Run without flags for a dry run; with --apply to execute.
require('dotenv').config({ path: require('path').join(__dirname, '..', '.env') });

const token = process.env.SUPABASE_ACCESS_TOKEN;
const ref = process.env.SUPABASE_PROJECT_REF || (() => { try { return new URL(process.env.SUPABASE_URL || '').hostname.split('.')[0]; } catch { return ''; } })() || 'guvonlbsalrthuqmdtsz';
const APPLY = process.argv.includes('--apply');

const DDL = `
create table if not exists partner_menu_items (
  id text primary key,
  partner_id uuid not null references partner_users (id) on delete cascade,
  name text not null,
  price numeric not null default 0 check (price >= 0),
  category text not null default 'Veg' check (category in ('Veg', 'Non-Veg')),
  orders integer not null default 0,
  image_asset text not null default '',
  image_url text,
  gst_percent numeric not null default 1 check (gst_percent >= 0),
  is_available boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists idx_partner_menu_items_partner_updated on partner_menu_items (partner_id, updated_at desc);
alter table partner_menu_items enable row level security;
`;

async function q(query) {
  const res = await fetch(`https://api.supabase.com/v1/projects/${ref}/database/query`, {
    method: 'POST',
    headers: { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({ query }),
  });
  const text = await res.text();
  let json;
  try {
    json = JSON.parse(text);
  } catch (_) {
    json = text;
  }
  if (!res.ok) throw new Error(`HTTP ${res.status}: ${text.slice(0, 500)}`);
  return json;
}

async function main() {
  if (!token || !token.startsWith('sbp_')) {
    console.error('SUPABASE_ACCESS_TOKEN missing/invalid');
    process.exit(1);
  }

  console.log('project ref:', ref);
  const existing = await q(
    "select table_name from information_schema.tables where table_schema='public' and table_name='partner_menu_items'",
  );
  const exists = Array.isArray(existing) && existing.length > 0;
  console.log('partner_menu_items exists:', exists);

  if (exists) {
    console.log('Nothing to do.');
    return;
  }

  console.log('--- DDL to apply (creates ONLY partner_menu_items) ---');
  console.log(DDL);
  console.log('--- end DDL ---');

  if (!APPLY) {
    console.log('DRY RUN: no changes made. Re-run with --apply to execute.');
    return;
  }

  await q(DDL);
  await q("notify pgrst, 'reload schema';");
  const check = await q('select count(*) as partner_menu_items from partner_menu_items');
  console.log('APPLIED. partner_menu_items rows:', JSON.stringify(check[0]));
}

main().catch((e) => {
  console.error('FAILED:', e.message);
  process.exit(1);
});
