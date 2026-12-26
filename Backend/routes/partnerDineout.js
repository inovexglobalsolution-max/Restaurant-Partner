'use strict';

const express = require('express');
const router = express.Router();
const { partnerAuth } = require('../utils/partnerAuth');
const store = require('../services/dineoutPartnerStore');

router.use(partnerAuth);

function fail(message) {
  const err = new Error(message);
  err.status = 400;
  return err;
}

function handle(fn) {
  return async (req, res, next) => {
    try {
      const result = await fn(req, res);
      res.json(result);
    } catch (err) {
      if (err && err.status) {
        res.status(err.status).json({ error: err.message });
        return;
      }
      next(err);
    }
  };
}

// ---- setup ----
router.get('/setup', handle(async () => store.getSetup()));
router.put('/setup', handle(async (req) => store.saveSetup(req.body || {})));

// ---- tables ----
router.get('/tables', handle(async () => ({ tables: store.listTables() })));
router.post('/tables', handle(async (req) => store.addTable(req.body || {})));
router.patch('/tables/:id', handle(async (req) => {
  const body = req.body || {};
  if (typeof body.active !== 'boolean') throw fail('active must be a boolean');
  return store.setTableActive(req.params.id, body.active);
}));
router.delete('/tables/:id', handle(async (req) => {
  store.deleteTable(req.params.id);
  return { ok: true };
}));

// ---- bookings ----
router.get('/bookings', handle(async () => ({ bookings: store.listBookings() })));
router.post('/bookings', handle(async (req) => store.createBooking(req.body || {})));
router.post('/bookings/:id/accept', handle(async (req) => store.setBookingStatus(req.params.id, 'Confirmed')));
router.post('/bookings/:id/decline', handle(async (req) => store.setBookingStatus(req.params.id, 'Declined')));
router.post('/bookings/:id/check-in', handle(async (req) => store.checkInBooking(req.params.id)));
router.post('/bookings/:id/cancel', handle(async (req) => {
  store.removeBooking(req.params.id);
  return { ok: true };
}));

// ---- orders ----
router.get('/orders', handle(async () => ({ orders: store.listOrders() })));
router.post('/orders', handle(async (req) => store.createOrder(req.body || {})));
router.patch('/orders/:id', handle(async (req) => {
  const body = req.body || {};
  if (typeof body.offerApplied !== 'boolean') throw fail('offerApplied must be a boolean');
  return store.setOrderOfferApplied(req.params.id, body.offerApplied);
}));
router.post('/orders/:id/payment', handle(async (req) => {
  const order = store.setOrderPaymentRequested(req.params.id, true);
  return order;
}));
router.post('/tables/:id/advance', handle(async (req) => {
  store.advanceTable(req.params.id);
  return { ok: true };
}));
router.post('/tables/:id/kot', handle(async (req) => {
  store.sendExtraKot(req.params.id);
  return { ok: true };
}));

// ---- shifts / offers ----
router.get('/shifts', handle(async () => ({ shifts: store.listShifts() })));
router.post('/shifts', handle(async (req) => store.addShift(req.body || {})));
router.get('/offers', handle(async () => ({ offers: store.listOffers() })));
router.post('/offers', handle(async (req) => store.addOffer(req.body || {})));

module.exports = router;
