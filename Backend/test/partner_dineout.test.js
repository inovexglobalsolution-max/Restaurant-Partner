'use strict';

process.env.SUPABASE_URL = '';
process.env.SUPABASE_SECRET_KEY = '';
process.env.SUPABASE_PUBLISHABLE_KEY = '';
process.env.JWT_SECRET = process.env.JWT_SECRET || 'test-secret';

const { test, before, after, beforeEach } = require('node:test');
const assert = require('node:assert/strict');
const http = require('node:http');
const jwt = require('jsonwebtoken');

const partnerStore = require('../services/partnerStore');
const dineoutPartnerStore = require('../services/dineoutPartnerStore');

let server;
let base;
let token;

async function call(path, { method = 'GET', body, auth = true } = {}) {
  const headers = { 'Content-Type': 'application/json' };
  if (auth) headers.Authorization = `Bearer ${token}`;
  const res = await fetch(base + path, {
    method,
    headers,
    body: body == null ? undefined : JSON.stringify(body),
  });
  return { status: res.status, body: await res.json().catch(() => ({})) };
}

before(async () => {
  const app = require('../index');
  server = http.createServer(app);
  await new Promise((resolve) => server.listen(0, resolve));
  base = `http://127.0.0.1:${server.address().port}`;
});

after(() => new Promise((resolve) => server.close(resolve)));

beforeEach(async () => {
  partnerStore.resetForTests();
  dineoutPartnerStore.resetForTests();
  const partner = await partnerStore.create({
    name: 'Ravi Sharma',
    email: 'ravi@royalkitchens.in',
    restaurantName: 'Royal Kitchens',
    phone: '9876543210',
    city: 'Chennai',
  });
  token = jwt.sign({ sub: partner.id, email: partner.email, role: 'partner' }, process.env.JWT_SECRET);
});

test('partner dineout setup defaults and put persists settings', async () => {
  const first = await call('/partner/v1/dineout/setup');
  assert.equal(first.status, 200);
  assert.equal(first.body.settings.accepting, true);

  const updated = await call('/partner/v1/dineout/setup', {
    method: 'PUT',
    body: { settings: { accepting: false } },
  });
  assert.equal(updated.status, 200);
  assert.equal(updated.body.settings.accepting, false);

  const second = await call('/partner/v1/dineout/setup');
  assert.equal(second.status, 200);
  assert.equal(second.body.settings.accepting, false);
});

test('partner dineout requires auth', async () => {
  const missing = await call('/partner/v1/dineout/setup', { auth: false });
  assert.equal(missing.status, 401);
});

test('tables can be created, patched and deleted', async () => {
  const created = await call('/partner/v1/dineout/tables', {
    method: 'POST',
    body: { id: 'T1', seats: 4, zone: 'Main Hall' },
  });
  assert.equal(created.status, 200);
  assert.equal(created.body.id, 'T1');

  const list = await call('/partner/v1/dineout/tables');
  assert.equal(list.body.tables.length, 1);

  const patched = await call('/partner/v1/dineout/tables/T1', {
    method: 'PATCH',
    body: { active: false },
  });
  assert.equal(patched.status, 200);
  assert.equal(patched.body.active, false);

  const removed = await call('/partner/v1/dineout/tables/T1', { method: 'DELETE' });
  assert.equal(removed.status, 200);
});

test('bookings can be created, accepted and checked in', async () => {
  const table = await call('/partner/v1/dineout/tables', {
    method: 'POST',
    body: { id: 'T1', seats: 4, zone: 'Main Hall' },
  });
  assert.equal(table.status, 200);

  const created = await call('/partner/v1/dineout/bookings', {
    method: 'POST',
    body: {
      tableId: 'T1',
      guestName: 'Test Guest',
      guests: 2,
      time: '8:00 PM',
      slotRange: '8:00 PM - 10:00 PM',
      eta: '30 mins',
      dishes: [{ name: 'Hyderabadi Chicken Biryani', qty: 1, price: 280, veg: false }],
    },
  });
  assert.equal(created.status, 200);
  assert.equal(created.body.status, 'New Request');
  assert.equal(created.body.dishes.length, 1);

  const accepted = await call(`/partner/v1/dineout/bookings/${created.body.id}/accept`, { method: 'POST' });
  assert.equal(accepted.status, 200);
  assert.equal(accepted.body.status, 'Confirmed');

  const checkedIn = await call(`/partner/v1/dineout/bookings/${created.body.id}/check-in`, { method: 'POST' });
  assert.equal(checkedIn.status, 200);
  assert.equal(checkedIn.body.source, 'OXRO App');
  assert.equal(checkedIn.body.items.length, 1);
  assert.equal(checkedIn.body.items[0].qty, 1);
});

test('orders can be created from catalog dishes and patched', async () => {
  const order = await call('/partner/v1/dineout/orders', {
    method: 'POST',
    body: {
      tableId: 'T9',
      guestName: 'Walk-in Guest',
      guests: 4,
      source: 'Walk-in',
      items: [{ dishId: 'D1', qty: 2 }],
    },
  });
  assert.equal(order.status, 200);
  assert.equal(order.body.items.length, 1);
  assert.equal(order.body.items[0].qty, 2);

  const patched = await call(`/partner/v1/dineout/orders/${order.body.id}`, {
    method: 'PATCH',
    body: { offerApplied: false },
  });
  assert.equal(patched.status, 200);
  assert.equal(patched.body.offerApplied, false);

  const paid = await call(`/partner/v1/dineout/orders/${order.body.id}/payment`, { method: 'POST' });
  assert.equal(paid.status, 200);
  assert.equal(paid.body.paymentRequested, true);
});

test('advance and kot endpoints work per table', async () => {
  const order = await call('/partner/v1/dineout/orders', {
    method: 'POST',
    body: { tableId: 'T5', source: 'Table QR', items: [{ dishId: 'D4', qty: 1 }] },
  });
  assert.equal(order.status, 200);

  const advance = await call('/partner/v1/dineout/tables/T5/advance', { method: 'POST' });
  assert.equal(advance.status, 200);

  const kot = await call('/partner/v1/dineout/tables/T5/kot', { method: 'POST' });
  assert.equal(kot.status, 200);
});
