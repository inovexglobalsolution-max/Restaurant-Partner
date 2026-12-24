'use strict';

const { nowIso, newId } = require('../utils/ids');
const { getSupabase, dbError } = require('../db/helpers');

const itemsByPartner = new Map(); // in-memory fallback (tests / no credentials)

const COLUMNS =
  'id, partner_id, name, price, category, orders, image_asset, image_url, gst_percent, is_available, created_at, updated_at';

function fromRow(item) {
  if (!item) return null;
  return {
    id: item.id,
    partnerId: item.partnerId,
    name: item.name || '',
    price: Number(item.price) || 0,
    category: item.category || 'Veg',
    orders: Number(item.orders) || 0,
    imageAsset: item.imageAsset || '',
    imageUrl: item.imageUrl || null,
    gstPercent: Number.isFinite(Number(item.gstPercent)) ? Number(item.gstPercent) : 1,
    isAvailable: item.isAvailable !== false,
    createdAt: item.createdAt,
    updatedAt: item.updatedAt,
  };
}

function fromDbRow(r) {
  if (!r) return null;
  return {
    id: r.id,
    partnerId: r.partner_id,
    name: r.name || '',
    price: Number(r.price) || 0,
    category: r.category || 'Veg',
    orders: Number(r.orders) || 0,
    imageAsset: r.image_asset || '',
    imageUrl: r.image_url || null,
    gstPercent: Number.isFinite(Number(r.gst_percent)) ? Number(r.gst_percent) : 1,
    isAvailable: r.is_available !== false,
    createdAt: r.created_at,
    updatedAt: r.updated_at,
  };
}

function toDbRow(partnerId, id, value, timestamps) {
  return {
    id,
    partner_id: partnerId,
    name: value.name,
    price: value.price,
    category: value.category,
    orders: value.orders,
    image_asset: value.imageAsset,
    image_url: value.imageUrl,
    gst_percent: value.gstPercent,
    is_available: value.isAvailable,
    ...timestamps,
  };
}

function bucket(partnerId) {
  if (!itemsByPartner.has(partnerId)) itemsByPartner.set(partnerId, new Map());
  return itemsByPartner.get(partnerId);
}

function normalize(data = {}, existing = null) {
  const name = String(data.name ?? existing?.name ?? '').trim();
  const price = Number(data.price ?? existing?.price ?? 0);
  const category = String(data.category ?? existing?.category ?? 'Veg').trim();
  if (!name) return { error: 'name is required', code: 400 };
  if (!Number.isFinite(price) || price < 0) return { error: 'price must be a valid number', code: 400 };
  if (!['Veg', 'Non-Veg'].includes(category)) return { error: 'category must be Veg or Non-Veg', code: 400 };
  const gstPercent = Number(data.gstPercent ?? existing?.gstPercent ?? 1);
  return {
    value: {
      name,
      price,
      category,
      orders: Number(existing?.orders ?? 0),
      imageAsset: String(data.imageAsset ?? existing?.imageAsset ?? '').trim(),
      imageUrl: data.imageUrl == null ? (existing?.imageUrl ?? null) : String(data.imageUrl).trim() || null,
      gstPercent: Number.isFinite(gstPercent) && gstPercent >= 0 ? gstPercent : 1,
      isAvailable: typeof data.isAvailable === 'boolean' ? data.isAvailable : (existing?.isAvailable !== false),
    },
  };
}

async function list(partnerId) {
  const sb = getSupabase();
  if (!sb) {
    return [...bucket(partnerId).values()].map(fromRow).sort((a, b) => String(b.updatedAt).localeCompare(String(a.updatedAt)));
  }
  const { data, error } = await sb
    .from('partner_menu_items')
    .select(COLUMNS)
    .eq('partner_id', partnerId)
    .order('updated_at', { ascending: false });
  if (error) throw dbError(error, 'partnerMenu.list');
  return (data || []).map(fromDbRow);
}

async function create(partnerId, data) {
  const normalized = normalize(data);
  if (normalized.error) return { error: normalized.error, code: normalized.code };
  const now = nowIso();
  const sb = getSupabase();
  if (!sb) {
    const item = { id: newId('dish'), partnerId, ...normalized.value, createdAt: now, updatedAt: now };
    bucket(partnerId).set(item.id, item);
    return { item: fromRow(item) };
  }
  const row = toDbRow(partnerId, newId('dish'), normalized.value, { created_at: now, updated_at: now });
  const { data: inserted, error } = await sb
    .from('partner_menu_items')
    .insert(row)
    .select(COLUMNS)
    .single();
  if (error) throw dbError(error, 'partnerMenu.create');
  return { item: fromDbRow(inserted) };
}

async function fetchDbItem(sb, partnerId, id) {
  const { data, error } = await sb
    .from('partner_menu_items')
    .select(COLUMNS)
    .eq('id', id)
    .eq('partner_id', partnerId)
    .maybeSingle();
  if (error) throw dbError(error, 'partnerMenu.get');
  return data || null;
}

async function update(partnerId, id, data) {
  const sb = getSupabase();
  if (!sb) {
    const store = bucket(partnerId);
    const existing = store.get(id);
    if (!existing) return { error: 'Menu item not found', code: 404 };
    const normalized = normalize({ ...existing, ...data }, existing);
    if (normalized.error) return { error: normalized.error, code: normalized.code };
    const item = { ...existing, ...normalized.value, updatedAt: nowIso() };
    store.set(id, item);
    return { item: fromRow(item) };
  }
  const existingRow = await fetchDbItem(sb, partnerId, id);
  if (!existingRow) return { error: 'Menu item not found', code: 404 };
  const existing = fromDbRow(existingRow);
  const normalized = normalize({ ...existing, ...data }, existing);
  if (normalized.error) return { error: normalized.error, code: normalized.code };
  const patch = toDbRow(partnerId, id, normalized.value, { updated_at: nowIso() });
  delete patch.id;
  delete patch.partner_id;
  delete patch.created_at;
  const { data: updated, error } = await sb
    .from('partner_menu_items')
    .update(patch)
    .eq('id', id)
    .eq('partner_id', partnerId)
    .select(COLUMNS)
    .maybeSingle();
  if (error) throw dbError(error, 'partnerMenu.update');
  if (!updated) return { error: 'Menu item not found', code: 404 };
  return { item: fromDbRow(updated) };
}

async function setAvailability(partnerId, id, isAvailable) {
  const sb = getSupabase();
  if (!sb) {
    const store = bucket(partnerId);
    const existing = store.get(id);
    if (!existing) return { error: 'Menu item not found', code: 404 };
    const item = { ...existing, isAvailable: !!isAvailable, updatedAt: nowIso() };
    store.set(id, item);
    return { item: fromRow(item) };
  }
  const { data, error } = await sb
    .from('partner_menu_items')
    .update({ is_available: !!isAvailable, updated_at: nowIso() })
    .eq('id', id)
    .eq('partner_id', partnerId)
    .select(COLUMNS)
    .maybeSingle();
  if (error) throw dbError(error, 'partnerMenu.setAvailability');
  if (!data) return { error: 'Menu item not found', code: 404 };
  return { item: fromDbRow(data) };
}

async function remove(partnerId, id) {
  const sb = getSupabase();
  if (!sb) {
    const store = bucket(partnerId);
    if (!store.has(id)) return { error: 'Menu item not found', code: 404 };
    store.delete(id);
    return { deleted: true };
  }
  const { data, error } = await sb
    .from('partner_menu_items')
    .delete()
    .eq('id', id)
    .eq('partner_id', partnerId)
    .select(COLUMNS)
    .maybeSingle();
  if (error) throw dbError(error, 'partnerMenu.remove');
  if (!data) return { error: 'Menu item not found', code: 404 };
  return { deleted: true };
}

function resetForTests() {
  itemsByPartner.clear();
}

module.exports = { list, create, update, setAvailability, remove, resetForTests };
