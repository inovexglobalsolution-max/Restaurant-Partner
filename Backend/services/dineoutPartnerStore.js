'use strict';

// In-memory dineout partner store. Mirrors the Dart DineOutStore model
// (camelCase JSON shape used by the Flutter client). Supabase persistence
// is intentionally out of scope for this pass; resetForTests() clears state.

const CATALOG = [
  { id: 'D1', name: 'Hyderabadi Chicken Biryani', qty: 0, rate: 280, regularRate: 320, veg: false, category: 'biryani' },
  { id: 'D2', name: 'Pepper Chicken Roast', qty: 0, rate: 220, regularRate: 250, veg: false, category: 'starters' },
  { id: 'D3', name: 'Paneer Tikka Masala', qty: 0, rate: 210, regularRate: 250, veg: true, category: 'starters' },
  { id: 'D4', name: 'Garlic Butter Naan', qty: 0, rate: 60, regularRate: 70, veg: true, category: 'breads' },
  { id: 'D5', name: 'Fresh Mint Lime Soda', qty: 0, rate: 80, regularRate: 90, veg: true, category: 'drinks' },
];

const DEFAULT_SETTINGS = {
  accepting: true,
  masterLive: true,
  walkInBuffer: true,
  preOrderEnabled: true,
  confirmMode: 'instant',
  holdTime: 15,
  maxParty: 8,
  zoneFilter: 'All',
};

const state = {
  settings: Object.assign({}, DEFAULT_SETTINGS),
  tables: new Map(),
  shifts: new Map(),
  offers: new Map(),
  bookings: new Map(),
  orders: new Map(),
};

let seq = { table: 1, booking: 1000, order: 2000, line: 1 };

function fail(message) {
  const err = new Error(message);
  err.status = 400;
  return err;
}

function list(map) {
  return Array.from(map.values());
}

function getSetup() {
  return {
    settings: Object.assign({}, state.settings),
    tables: list(state.tables),
    shifts: list(state.shifts),
    offers: list(state.offers),
  };
}

function saveSetup(patch) {
  const body = patch || {};
  if (body.settings && typeof body.settings === 'object') {
    state.settings = Object.assign({}, state.settings, body.settings);
  }
  if (Array.isArray(body.tables)) {
    state.tables = new Map();
    for (const t of body.tables) state.tables.set(t.id, t);
  }
  if (Array.isArray(body.shifts)) {
    state.shifts = new Map();
    for (const s of body.shifts) state.shifts.set(s.name, s);
  }
  if (Array.isArray(body.offers)) {
    state.offers = new Map();
    for (const o of body.offers) state.offers.set(o.title, o);
  }
  return getSetup();
}

function listTables() {
  return list(state.tables);
}

function addTable(data) {
  const id = String((data && data.id) || '').trim();
  if (!id) throw fail('table id is required');
  if (state.tables.has(id)) throw fail('table id already exists');
  const seats = Number(data.seats);
  if (!Number.isInteger(seats) || seats < 1) throw fail('seats must be a positive integer');
  const zone = data.zone ? String(data.zone) : 'Main Hall';
  const table = { id, seats, zone, status: 'free', active: true };
  state.tables.set(id, table);
  return table;
}

function setTableActive(id, active) {
  const table = state.tables.get(id);
  if (!table) throw fail('table not found');
  table.active = !!active;
  return table;
}

function deleteTable(id) {
  if (!state.tables.delete(id)) throw fail('table not found');
}

function listBookings() {
  return list(state.bookings);
}

function createBooking(data) {
  const tableId = String((data && data.tableId) || '').trim();
  const guestName = String((data && data.guestName) || '').trim();
  const guests = Number((data && data.guests));
  if (!tableId) throw fail('tableId is required');
  if (!guestName) throw fail('guestName is required');
  if (!Number.isInteger(guests) || guests < 1) throw fail('guests must be a positive integer');
  const id = 'B' + (seq.booking++);
  const booking = {
    id,
    tableId,
    guestName,
    phone: (data && data.phone) || null,
    guests,
    time: (data && data.time) || null,
    slotRange: (data && data.slotRange) || null,
    eta: (data && data.eta) || null,
    status: 'New Request',
    offer: (data && data.offer) || 'None',
    tier: (data && data.tier) || 'Regular',
    history: (data && data.history) || 'Today',
    zone: 'Main Hall',
    diet: 'No Diet',
    notes: (data && data.notes) || null,
    dishes: Array.isArray(data && data.dishes) ? data.dishes : [],
    prepStarted: false,
  };
  state.bookings.set(id, booking);
  return booking;
}

function setBookingStatus(id, status) {
  const booking = state.bookings.get(id);
  if (!booking) throw fail('booking not found');
  if (status === 'Confirmed') booking.status = 'Confirmed';
  else if (status === 'Declined') booking.status = 'Declined';
  else throw fail('invalid status');
  return booking;
}

function removeBooking(id) {
  if (!state.bookings.delete(id)) throw fail('booking not found');
}

function checkInBooking(id) {
  const booking = state.bookings.get(id);
  if (!booking) throw fail('booking not found');
  if (booking.status !== 'Confirmed' && booking.status !== 'New Request') {
    throw fail('booking is not confirmed');
  }
  const orderId = 'O' + (seq.order++);
  const lines = [];
  const dishes = Array.isArray(booking.dishes) ? booking.dishes : [];
  for (let i = 0; i < dishes.length; i++) {
    const d = dishes[i];
    if (!d || !d.name) continue;
    lines.push({
      id: booking.id + '-L' + (i + 1),
      name: d.name,
      qty: Number(d.qty) || 0,
      rate: Number(d.price) || 0,
      regularRate: Number(d.price) || 0,
      veg: !!d.veg,
      category: 'preorder',
      status: booking.prepStarted ? 'Preparing' : 'New from App',
      isAddon: false,
      pendingAddonQty: 0,
    });
  }
  const order = {
    id: orderId,
    tableId: booking.tableId,
    guestName: booking.guestName,
    guests: booking.guests,
    source: 'OXRO App',
    items: lines,
    kitchenStage: 'Preparing',
    paymentRequested: false,
    offerApplied: true,
  };
  state.orders.set(orderId, order);
  const table = state.tables.get(booking.tableId);
  if (table && table.status === 'free') table.status = 'seated';
  state.bookings.delete(id);
  return order;
}

function listOrders() {
  return list(state.orders);
}

function createOrder(data) {
  const tableId = String((data && data.tableId) || '').trim();
  if (!tableId) throw fail('tableId is required');
  const id = 'O' + (seq.order++);
  const order = {
    id,
    tableId,
    guestName: (data && data.guestName) || null,
    guests: Number((data && data.guests) || 0),
    source: (data && data.source) || 'Table QR',
    items: [],
    kitchenStage: (data && data.kitchenStage) || 'Preparing',
    paymentRequested: false,
    offerApplied: (data && data.offerApplied) !== false,
  };
  const rawItems = Array.isArray(data && data.items) ? data.items : [];
  for (const item of rawItems) {
    if (!item) continue;
    if (item.dishId) {
      const dish = CATALOG.find(function (c) { return c.id === item.dishId; });
      if (!dish) throw fail('unknown dishId ' + item.dishId);
      order.items.push({
        id: id + '-L' + (order.items.length + 1),
        name: dish.name,
        qty: Number(item.qty) || 0,
        rate: dish.rate,
        regularRate: dish.regularRate,
        veg: dish.veg,
        category: dish.category,
        status: 'Preparing',
        isAddon: false,
        pendingAddonQty: 0,
      });
    } else if (item.name) {
      order.items.push({
        id: id + '-L' + (order.items.length + 1),
        name: item.name,
        qty: Number(item.qty) || 0,
        rate: Number(item.rate) || 0,
        regularRate: Number(item.regularRate) || Number(item.rate) || 0,
        veg: !!item.veg,
        category: item.category || 'Other',
        status: 'Preparing',
        isAddon: !!item.isAddon,
        pendingAddonQty: Number(item.pendingAddonQty) || 0,
      });
    }
  }
  state.orders.set(id, order);
  return order;
}

function setOrderOfferApplied(id, offerApplied) {
  const order = state.orders.get(id);
  if (!order) throw fail('order not found');
  if (typeof offerApplied !== 'boolean') throw fail('offerApplied must be a boolean');
  order.offerApplied = offerApplied;
  return order;
}

function setOrderPaymentRequested(id, paymentRequested) {
  const order = state.orders.get(id);
  if (!order) throw fail('order not found');
  if (typeof paymentRequested !== 'boolean') throw fail('paymentRequested must be a boolean');
  order.paymentRequested = paymentRequested;
  return order;
}

function advanceOrder(id) {
  const order = state.orders.get(id);
  if (!order) throw fail('order not found');
  if (order.kitchenStage === 'New from App') {
    order.kitchenStage = 'Preparing';
    for (const item of order.items) {
      if (item.status === 'New from App') item.status = 'Preparing';
    }
  } else if (order.kitchenStage === 'Preparing') {
    order.kitchenStage = 'Served';
    for (const item of order.items) {
      if (item.status === 'Preparing') item.status = 'Served';
    }
  } else {
    throw fail('order is already served');
  }
  return order;
}

function advanceTable(tableId) {
  for (const order of listOrders()) {
    if (order.tableId === tableId) advanceOrder(order.id);
  }
}

function sendExtraKot(tableId) {
  for (const order of listOrders()) {
    if (order.tableId !== tableId) continue;
    for (const item of order.items) {
      if (item.pendingAddonQty > 0) {
        item.status = 'Preparing';
        item.pendingAddonQty = 0;
        item.isAddon = false;
      }
    }
    if (order.kitchenStage === 'Served') order.kitchenStage = 'Preparing';
  }
}

function listShifts() {
  return list(state.shifts);
}

function addShift(data) {
  const name = String((data && data.name) || '').trim();
  if (!name) throw fail('shift name is required');
  if (state.shifts.has(name)) throw fail('shift name already exists');
  const start = String((data && data.start) || '').trim();
  const end = String((data && data.end) || '').trim();
  if (!start || !end) throw fail('shift start and end are required');
  if (start === end) throw fail('shift start and end must differ');
  const shift = {
    name,
    start,
    end,
    open: data ? data.open !== false : true,
    tables: Number((data && data.tables) || 8),
  };
  state.shifts.set(name, shift);
  return shift;
}

function listOffers() {
  return list(state.offers);
}

function addOffer(data) {
  const title = String((data && data.title) || '').trim();
  if (!title) throw fail('offer title is required');
  if (state.offers.has(title)) throw fail('offer title already exists');
  const offer = {
    title,
    hours: (data && data.hours) || 'All Dining Hours',
    minBill: (data && data.minBill) || 'No Min Bill',
    active: data ? data.active !== false : true,
  };
  state.offers.set(title, offer);
  return offer;
}

function resetForTests() {
  state.settings = Object.assign({}, DEFAULT_SETTINGS);
  state.tables = new Map();
  state.shifts = new Map();
  state.offers = new Map();
  state.bookings = new Map();
  state.orders = new Map();
  seq = { table: 1, booking: 1000, order: 2000, line: 1 };
}

module.exports = {
  CATALOG,
  getSetup,
  saveSetup,
  listTables,
  addTable,
  setTableActive,
  deleteTable,
  listBookings,
  createBooking,
  setBookingStatus,
  removeBooking,
  checkInBooking,
  listOrders,
  createOrder,
  setOrderOfferApplied,
  setOrderPaymentRequested,
  advanceOrder,
  advanceTable,
  sendExtraKot,
  listShifts,
  addShift,
  listOffers,
  addOffer,
  resetForTests,
};
