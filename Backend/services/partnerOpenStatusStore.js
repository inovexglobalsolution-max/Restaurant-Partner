'use strict';

const partnerStore = require('./partnerStore');

/**
 * Open/closed status lives on partner_users.profile.isOpen, so it
 * persists across server restarts. Absent profile flag means open.
 */
async function get(partnerId) {
  const record = await partnerStore.getById(partnerId);
  if (!record) return true;
  const value = record.profile && typeof record.profile === 'object' ? record.profile.isOpen : undefined;
  return value !== false;
}

async function set(partnerId, isOpen) {
  const record = await partnerStore.getById(partnerId);
  if (record) {
    await partnerStore.updateProfile(partnerId, { profile: { isOpen: !!isOpen } });
  }
  return !!isOpen;
}

function resetForTests() {
  // No in-memory state to clear: partner records are reset via
  // partnerStore.resetForTests() in each suite's beforeEach.
}

module.exports = { get, set, resetForTests };
