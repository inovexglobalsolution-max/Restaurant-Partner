import 'package:flutter/foundation.dart';

@immutable
class BookingDish {
  const BookingDish({required this.name, required this.qty, required this.price, required this.veg});
  final String name;
  final int qty;
  final int price;
  final bool veg;
}

class Booking {
  Booking({
    required this.id,
    required this.tableId,
    required this.guestName,
    required this.phone,
    required this.guests,
    required this.time,
    required this.slotRange,
    required this.eta,
    required this.status,
    required this.offer,
    required this.tier,
    required this.history,
    required this.zone,
    required this.diet,
    required this.notes,
    required this.dishes,
  });

  final String id;
  final String tableId;
  final String guestName;
  final String phone;
  final int guests;
  final String time;
  final String slotRange;
  final String eta;
  String status;
  final String offer;
  final String tier;
  final String history;
  final String zone;
  final String diet;
  final String notes;
  final List<BookingDish> dishes;
  bool prepStarted = false;
  bool get isNew => status == 'New Request' || status == 'Pre-ordered';
}

class DiningTable {
  DiningTable({required this.id, required this.seats, required this.zone, this.status = 'free', this.active = true});
  String id;
  int seats;
  String zone;
  String status; // free, reserved, seated
  bool active;
}

class OrderLine {
  OrderLine({
    required this.id,
    required this.name,
    required this.qty,
    required this.rate,
    required this.regularRate,
    required this.veg,
    required this.category,
    this.status = 'Preparing',
    this.isAddon = false,
    this.pendingAddonQty = 0,
  });

  final String id;
  String name;
  int qty;
  int rate;
  int regularRate;
  bool veg;
  String category;
  String status;
  bool isAddon;
  int pendingAddonQty;
  int get total => qty * rate;
  int get regularTotal => qty * regularRate;
}

class DiningOrder {
  DiningOrder({
    required this.tableId,
    required this.guestName,
    required this.guests,
    required this.source,
    required this.items,
    this.kitchenStage = 'Preparing',
  });

  final String tableId;
  final String guestName;
  final int guests;
  final String source;
  final List<OrderLine> items;
  String kitchenStage;
  bool paymentRequested = false;
  bool offerApplied = true;
}

class BillSummary {
  const BillSummary({
    required this.regularTotal,
    required this.menuSavings,
    required this.subtotal,
    required this.offerDiscount,
    required this.taxable,
    required this.gst,
    required this.cgst,
    required this.sgst,
    required this.platformFee,
    required this.feeGst,
    required this.grandTotal,
    required this.totalSavings,
  });

  final int regularTotal;
  final int menuSavings;
  final int subtotal;
  final int offerDiscount;
  final int taxable;
  final int gst;
  final int cgst;
  final int sgst;
  final int platformFee;
  final int feeGst;
  final int grandTotal;
  final int totalSavings;
}

class HistoryEntry {
  HistoryEntry({
    required this.id,
    required this.guestName,
    required this.tableId,
    required this.guests,
    required this.dateLabel,
    required this.dateGroup,
    required this.paymentMode,
    required this.completed,
    required this.items,
    required this.summary,
    this.itemsSummary,
  });

  final String id;
  final String guestName;
  final String tableId;
  final int guests;
  final String dateLabel;
  final String dateGroup; // today, yesterday, week
  final String paymentMode;
  final bool completed;
  final List<OrderLine> items;
  final BillSummary summary;
  final String? itemsSummary;
}

class DiningShift {
  DiningShift({required this.name, required this.start, required this.end, this.open = true, this.tables = 8});
  String name;
  String start;
  String end;
  bool open;
  int tables;
  String get timeLabel => '${_time(start)} \u2013 ${_time(end)}';
  static String _time(String value) {
    final parts = value.split(':');
    final h = int.tryParse(parts.first) ?? 0;
    final m = parts.length > 1 ? parts[1] : '00';
    final suffix = h >= 12 ? 'PM' : 'AM';
    final hour = h % 12 == 0 ? 12 : h % 12;
    return '$hour:$m $suffix';
  }
}

class DiningOffer {
  DiningOffer({required this.title, required this.hours, required this.minBill, this.active = true});
  String title;
  String hours;
  String minBill;
  bool active;
}

class InvoiceData {
  const InvoiceData({
    required this.invoiceNo,
    required this.guestName,
    required this.tableId,
    required this.guests,
    required this.dateLabel,
    required this.paymentMode,
    required this.items,
    required this.summary,
    this.itemsSummary,
    this.isPaid = true,
  });

  final String invoiceNo;
  final String guestName;
  final String tableId;
  final int guests;
  final String dateLabel;
  final String paymentMode;
  final List<OrderLine> items;
  final BillSummary summary;
  final String? itemsSummary;
  final bool isPaid;
}

extension FirstOrNullX<T> on Iterable<T> {
  T? get firstOrNull {
    final iterator = this.iterator;
    return iterator.moveNext() ? iterator.current : null;
  }
}

