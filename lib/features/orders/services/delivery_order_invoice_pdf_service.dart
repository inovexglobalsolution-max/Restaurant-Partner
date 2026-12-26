import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../data/delivery_order_store.dart';

/// Creates branded OXRO Partner invoices in A4 or 80 mm thermal format.
/// All amounts are read from DeliveryOrderRecord; missing rates are not guessed.
class DeliveryOrderInvoicePdfService {
  DeliveryOrderInvoicePdfService._();

  static const _navy = PdfColors.blue900;
  static const _blue = PdfColors.blue700;
  static const _paleBlue = PdfColors.blue50;
  static const _muted = PdfColors.grey700;
  static const _border = PdfColors.grey300;
  static const _thermalInk = PdfColors.black;
  static const _thermalMuted = PdfColors.grey700;

  static Future<Uint8List> build(
    DeliveryOrderRecord order, {
    bool thermal = false,
  }) async {
    final document = pw.Document(
      title: 'Tax Invoice ${order.invoiceNumber}',
      author: 'OXRO Partner - Royal Kitchens',
      subject: 'Restaurant order tax invoice',
    );
    final logo = await _loadLogo(thermal: thermal);

    if (thermal) {
      document.addPage(
        pw.Page(
          pageFormat: PdfPageFormat(
            80 * PdfPageFormat.mm,
            _thermalHeightMm(order) * PdfPageFormat.mm,
          ),
          margin: const pw.EdgeInsets.all(3.5 * PdfPageFormat.mm),
          build: (_) => _thermalReceipt(order, logo),
        ),
      );
    } else {
      document.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.fromLTRB(36, 34, 36, 42),
          footer: (context) => pw.Container(
            margin: const pw.EdgeInsets.only(top: 14),
            padding: const pw.EdgeInsets.only(top: 7),
            decoration: const pw.BoxDecoration(
              border: pw.Border(top: pw.BorderSide(color: _border, width: .7)),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'OXRO Partner  •  Computer-generated invoice',
                  style: const pw.TextStyle(fontSize: 8, color: _muted),
                ),
                pw.Text(
                  'Page ${context.pageNumber} of ${context.pagesCount}',
                  style: const pw.TextStyle(fontSize: 8, color: _muted),
                ),
              ],
            ),
          ),
          build: (_) => [
            _brandHeader(logo, thermal: false),
            pw.SizedBox(height: 16),
            _restaurantPanel(),
            pw.SizedBox(height: 13),
            _invoiceMeta(order),
            pw.SizedBox(height: 13),
            _customerAndDelivery(order),
            pw.SizedBox(height: 18),
            pw.Text(
              'ITEMIZED SUMMARY',
              style: pw.TextStyle(
                fontSize: 10,
                fontWeight: pw.FontWeight.bold,
                color: _navy,
                letterSpacing: .8,
              ),
            ),
            pw.SizedBox(height: 8),
            _a4Items(order),
            pw.SizedBox(height: 15),
            _a4Totals(order),
            if (!order.invoiceDetailsAvailable || order.itemSubtotal == null) ...[
              pw.SizedBox(height: 9),
              _missingRatesNote(),
            ],
            pw.SizedBox(height: 16),
            pw.Container(
              padding: const pw.EdgeInsets.all(13),
              decoration: pw.BoxDecoration(
                color: PdfColors.grey100,
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                children: [
                  pw.Text(
                    'AMOUNT IN WORDS',
                    style: pw.TextStyle(
                      fontSize: 8,
                      color: _muted,
                      fontWeight: pw.FontWeight.bold,
                      letterSpacing: .6,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    'Rupees ${_amountInWords(order.invoiceTotal ?? order.displayAmount)} Only',
                    style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                      color: _navy,
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 22),
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'Thank you for ordering with Royal Kitchens.',
                        style: pw.TextStyle(
                          fontSize: 10,
                          color: _navy,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        'For billing queries, please quote invoice ${order.invoiceNumber}.',
                        style: const pw.TextStyle(fontSize: 8, color: _muted),
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(width: 20),
                pw.Column(
                  children: [
                    pw.Container(width: 132, height: 1, color: _border),
                    pw.SizedBox(height: 5),
                    pw.Text(
                      'Authorized Signatory',
                      style: const pw.TextStyle(fontSize: 8, color: _muted),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      );
    }

    return document.save();
  }

  static Future<pw.MemoryImage?> _loadLogo({required bool thermal}) async {
    final asset = thermal
        ? 'assets/images/oxro_app_logo_mono.png'
        : 'assets/images/oxro_app_logo.png';
    try {
      final data = await rootBundle.load(asset);
      return pw.MemoryImage(data.buffer.asUint8List());
    } catch (_) {
      // Keep invoice generation available if an app build omits the logo asset.
      return null;
    }
  }

  static pw.Widget _brandHeader(pw.MemoryImage? logo, {required bool thermal}) {
    final background = thermal ? PdfColors.white : _navy;
    final foreground = thermal ? PdfColors.black : PdfColors.white;
    final secondary = thermal ? PdfColors.grey700 : PdfColors.blue100;
    return pw.Container(
      padding: pw.EdgeInsets.symmetric(
        horizontal: thermal ? 4 : 11,
        vertical: thermal ? 4 : 9,
      ),
      decoration: pw.BoxDecoration(
        color: background,
        border: thermal ? pw.Border.all(color: PdfColors.grey600, width: .6) : null,
        borderRadius: pw.BorderRadius.circular(thermal ? 3 : 8),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          if (logo != null)
            pw.Container(
              width: thermal ? 13 * PdfPageFormat.mm : 22 * PdfPageFormat.mm,
              height: thermal ? 13 * PdfPageFormat.mm : 22 * PdfPageFormat.mm,
              padding: const pw.EdgeInsets.all(1),
              decoration: pw.BoxDecoration(
                color: PdfColors.white,
                borderRadius: pw.BorderRadius.circular(3),
              ),
              child: pw.Image(logo, fit: pw.BoxFit.contain),
            )
          else
            pw.Text(
              'OXRO',
              style: pw.TextStyle(
                color: foreground,
                fontSize: thermal ? 12 : 20,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          pw.SizedBox(width: thermal ? 3 * PdfPageFormat.mm : 10),
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text(
                  'TAX INVOICE',
                  style: pw.TextStyle(
                    color: foreground,
                    fontSize: thermal ? 8 : 14,
                    fontWeight: pw.FontWeight.bold,
                    letterSpacing: .6,
                  ),
                ),
                pw.SizedBox(height: 2),
                pw.Text(
                  thermal ? '80 MM CUSTOMER COPY' : 'RESTAURANT ORDER BILL',
                  style: pw.TextStyle(
                    color: secondary,
                    fontSize: thermal ? 5.2 : 7,
                    letterSpacing: .3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _restaurantPanel() => pw.Container(
    padding: const pw.EdgeInsets.all(12),
    decoration: pw.BoxDecoration(
      color: PdfColors.grey50,
      border: pw.Border.all(color: _border),
      borderRadius: pw.BorderRadius.circular(8),
    ),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'ROYAL KITCHENS',
                style: pw.TextStyle(
                  fontSize: 13,
                  fontWeight: pw.FontWeight.bold,
                  color: _navy,
                ),
              ),
              pw.SizedBox(height: 4),
              _smallText('42 Anna Salai, Teynampet, Chennai - 600018'),
              _smallText('Tamil Nadu  •  State Code: 33'),
            ],
          ),
        ),
        pw.SizedBox(width: 16),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            _smallText('GSTIN: 33AABCR4821K1Z9'),
            _smallText('FSSAI: 12423002001482'),
            _smallText('SAC: 996331'),
          ],
        ),
      ],
    ),
  );

  static pw.Widget _invoiceMeta(DeliveryOrderRecord order) => pw.Row(
    children: [
      _metaTile('INVOICE NUMBER', order.invoiceNumber),
      pw.SizedBox(width: 8),
      _metaTile('ORDER ID', order.id),
      pw.SizedBox(width: 8),
      _metaTile('INVOICE DATE', order.invoiceDate),
    ],
  );

  static pw.Widget _metaTile(String label, String value) => pw.Expanded(
    child: pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 9, vertical: 9),
      decoration: pw.BoxDecoration(
        color: _paleBlue,
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              color: _muted,
              fontSize: 6.5,
              fontWeight: pw.FontWeight.bold,
              letterSpacing: .5,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            value,
            maxLines: 2,
            style: pw.TextStyle(
              color: _navy,
              fontSize: 9,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ],
      ),
    ),
  );

  static pw.Widget _customerAndDelivery(DeliveryOrderRecord order) => pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Expanded(
        child: _detailPanel(
          'BILL TO',
          [
            order.customerName,
            if (order.customerPhone.isNotEmpty) order.customerPhone,
            if (order.deliveryAddress.isNotEmpty) order.deliveryAddress,
          ],
        ),
      ),
      pw.SizedBox(width: 10),
      pw.Expanded(
        child: _detailPanel(
          'ORDER DETAILS',
          [
            'Rider: ${order.riderName}',
            'Payment: ${order.paymentLabel}',
            'Preparation: ${order.prepMinutes} minutes',
            if (order.deliveryNote.isNotEmpty) 'Note: ${order.deliveryNote}',
          ],
        ),
      ),
    ],
  );

  static pw.Widget _detailPanel(String title, List<String> lines) => pw.Container(
    padding: const pw.EdgeInsets.all(11),
    decoration: pw.BoxDecoration(
      border: pw.Border.all(color: _border),
      borderRadius: pw.BorderRadius.circular(7),
    ),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          title,
          style: pw.TextStyle(
            fontSize: 8,
            color: _blue,
            fontWeight: pw.FontWeight.bold,
            letterSpacing: .6,
          ),
        ),
        pw.SizedBox(height: 6),
        for (final line in lines)
          pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 3),
            child: pw.Text(
              line,
              style: const pw.TextStyle(fontSize: 8, color: _navy),
            ),
          ),
      ],
    ),
  );

  static pw.Widget _a4Items(DeliveryOrderRecord order) {
    final rows = order.items.map((item) {
      final description = item.description.isEmpty
          ? item.name
          : '${item.name}\n${item.description}';
      return [
        description,
        '${item.quantity}',
        item.rate == null ? '—' : 'INR ${item.rate}',
        item.lineTotal == null ? '—' : 'INR ${item.lineTotal}',
      ];
    }).toList();

    return pw.TableHelper.fromTextArray(
      headers: const ['ITEM DESCRIPTION', 'QTY', 'RATE', 'AMOUNT'],
      data: rows,
      headerStyle: pw.TextStyle(
        color: PdfColors.white,
        fontSize: 8,
        fontWeight: pw.FontWeight.bold,
      ),
      cellStyle: const pw.TextStyle(fontSize: 8),
      headerDecoration: const pw.BoxDecoration(color: _navy),
      cellAlignment: pw.Alignment.centerLeft,
      cellPadding: const pw.EdgeInsets.symmetric(horizontal: 7, vertical: 7),
      border: pw.TableBorder.all(color: _border, width: .45),
    );
  }

  static pw.Widget _a4Totals(DeliveryOrderRecord order) {
    final rows = <List<String>>[];
    if (order.invoiceDetailsAvailable && order.itemSubtotal != null) {
      rows.add(['Item subtotal', _inr(order.itemSubtotal!)]);
      if (order.packagingCharges > 0) {
        rows.add(['Packaging charges', _inr(order.packagingCharges)]);
      }
      rows.add(['Taxable value', _inr(order.taxableValue!)]);
      rows.add(['GST on food (5%)', _inr(order.gstTotal!)]);
      rows.add(['  CGST (2.5%)', _inr(order.cgst!)]);
      rows.add(['  SGST (2.5%)', _inr(order.sgst!)]);
      rows.add(['OXRO platform fee (15%)', _inr(order.platformFee!)]);
      rows.add(['Platform fee GST (18%)', _inr(order.platformFeeGst!)]);
    } else {
      rows.add(['Recorded order amount', _inr(order.displayAmount)]);
    }

    return pw.Align(
      alignment: pw.Alignment.centerRight,
      child: pw.Container(
        width: 275,
        padding: const pw.EdgeInsets.all(12),
        decoration: pw.BoxDecoration(
          color: PdfColors.grey50,
          border: pw.Border.all(color: _border),
          borderRadius: pw.BorderRadius.circular(8),
        ),
        child: pw.Column(
          children: [
            for (final row in rows)
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 3),
                child: pw.Row(
                  children: [
                    pw.Expanded(
                      child: pw.Text(
                        row[0],
                        style: const pw.TextStyle(fontSize: 8, color: _muted),
                      ),
                    ),
                    pw.Text(
                      row[1],
                      style: pw.TextStyle(
                        fontSize: 8,
                        color: _navy,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            pw.SizedBox(height: 4),
            pw.Container(height: 1, color: _border),
            pw.SizedBox(height: 7),
            pw.Row(
              children: [
                pw.Expanded(
                  child: pw.Text(
                    'GRAND TOTAL',
                    style: pw.TextStyle(
                      fontSize: 11,
                      color: _navy,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
                pw.Text(
                  _inr(order.invoiceTotal ?? order.displayAmount),
                  style: pw.TextStyle(
                    fontSize: 14,
                    color: _blue,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static pw.Widget _missingRatesNote() => pw.Container(
    padding: const pw.EdgeInsets.all(9),
    decoration: pw.BoxDecoration(
      color: PdfColors.amber50,
      border: pw.Border.all(color: PdfColors.amber200),
      borderRadius: pw.BorderRadius.circular(6),
    ),
    child: pw.Text(
      'A complete item-rate and tax breakup was not available in the source order record. The recorded order amount is shown without estimating missing values.',
      style: const pw.TextStyle(fontSize: 8, color: PdfColors.brown800),
    ),
  );

  static pw.Widget _thermalReceipt(
    DeliveryOrderRecord order,
    pw.MemoryImage? logo,
  ) => pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.stretch,
    children: [
      _brandHeader(logo, thermal: true),
      pw.SizedBox(height: 8),
      pw.Text(
        'ROYAL KITCHENS',
        textAlign: pw.TextAlign.center,
        style: pw.TextStyle(
          fontSize: 11,
          fontWeight: pw.FontWeight.bold,
          color: _thermalInk,
        ),
      ),
      pw.Text(
        '42 Anna Salai, Teynampet, Chennai - 600018',
        textAlign: pw.TextAlign.center,
        style: const pw.TextStyle(fontSize: 6.2, color: _thermalMuted),
      ),
      pw.Text(
        'GSTIN: 33AABCR4821K1Z9  •  FSSAI: 12423002001482',
        textAlign: pw.TextAlign.center,
        style: const pw.TextStyle(fontSize: 5.7, color: _thermalMuted),
      ),
      pw.SizedBox(height: 6),
      _thermalDivider(),
      _thermalInfoRow('Invoice No.', order.invoiceNumber),
      _thermalInfoRow('Order ID', order.id),
      _thermalInfoRow('Invoice Date', order.invoiceDate),
      _thermalInfoRow('Customer', order.customerName),
      if (order.customerPhone.isNotEmpty)
        _thermalInfoRow('Phone', order.customerPhone),
      if (order.deliveryAddress.isNotEmpty)
        _thermalInfoRow('Address', order.deliveryAddress),
      _thermalInfoRow('Rider', order.riderName),
      _thermalInfoRow('Payment', order.paymentLabel),
      if (order.deliveryNote.isNotEmpty)
        _thermalInfoRow('Order note', order.deliveryNote),
      pw.SizedBox(height: 5),
      _thermalDivider(),
      pw.SizedBox(height: 5),
      pw.Text(
        'ITEMS',
        style: pw.TextStyle(
          fontSize: 7,
          fontWeight: pw.FontWeight.bold,
          color: _thermalInk,
        ),
      ),
      pw.SizedBox(height: 4),
      for (final item in order.items) ...[
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    '${item.quantity} x ${item.name}',
                    style: pw.TextStyle(
                      fontSize: 7,
                      fontWeight: pw.FontWeight.bold,
                      color: _thermalInk,
                    ),
                  ),
                  if (item.description.isNotEmpty)
                    pw.Text(
                      item.description,
                      style: const pw.TextStyle(fontSize: 5.7, color: _thermalMuted),
                    ),
                  if (item.rate != null)
                    pw.Text(
                      'Rate: ${_inr(item.rate!)} each',
                      style: const pw.TextStyle(fontSize: 5.7, color: _thermalMuted),
                    ),
                ],
              ),
            ),
            pw.SizedBox(width: 4),
            pw.Text(
              item.lineTotal == null ? '—' : _inr(item.lineTotal!),
              style: pw.TextStyle(
                fontSize: 7,
                fontWeight: pw.FontWeight.bold,
                color: _thermalInk,
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 5),
      ],
      _thermalDivider(),
      pw.SizedBox(height: 5),
      ..._thermalTotalRows(order),
      pw.SizedBox(height: 4),
      _thermalDivider(),
      pw.SizedBox(height: 6),
      pw.Row(
        children: [
          pw.Expanded(
            child: pw.Text(
              'GRAND TOTAL',
              style: pw.TextStyle(
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
                color: _thermalInk,
              ),
            ),
          ),
          pw.Text(
            _inr(order.invoiceTotal ?? order.displayAmount),
            style: pw.TextStyle(
              fontSize: 11,
              fontWeight: pw.FontWeight.bold,
              color: _thermalInk,
            ),
          ),
        ],
      ),
      pw.SizedBox(height: 5),
      pw.Text(
        'Amount in words: Rupees ${_amountInWords(order.invoiceTotal ?? order.displayAmount)} Only',
        style: const pw.TextStyle(fontSize: 5.8, color: _thermalMuted),
      ),
      if (!order.invoiceDetailsAvailable || order.itemSubtotal == null) ...[
        pw.SizedBox(height: 5),
        pw.Text(
          'Detailed item rates and tax breakup were not available in the source record.',
          style: const pw.TextStyle(fontSize: 5.5, color: _thermalMuted),
        ),
      ],
      pw.SizedBox(height: 10),
      _thermalDivider(),
      pw.SizedBox(height: 7),
      pw.Text(
        'THANK YOU FOR ORDERING!',
        textAlign: pw.TextAlign.center,
        style: pw.TextStyle(
          fontSize: 8,
          fontWeight: pw.FontWeight.bold,
          color: _thermalInk,
        ),
      ),
      pw.SizedBox(height: 3),
      pw.Text(
        'Powered by OXRO Partner',
        textAlign: pw.TextAlign.center,
        style: const pw.TextStyle(fontSize: 6, color: _thermalMuted),
      ),
    ],
  );

  static List<pw.Widget> _thermalTotalRows(DeliveryOrderRecord order) {
    final rows = <List<String>>[];
    if (order.invoiceDetailsAvailable && order.itemSubtotal != null) {
      rows.add(['Item subtotal', _inr(order.itemSubtotal!)]);
      if (order.packagingCharges > 0) {
        rows.add(['Packaging', _inr(order.packagingCharges)]);
      }
      rows.add(['Taxable value', _inr(order.taxableValue!)]);
      rows.add(['GST (5%)', _inr(order.gstTotal!)]);
      rows.add(['  CGST (2.5%)', _inr(order.cgst!)]);
      rows.add(['  SGST (2.5%)', _inr(order.sgst!)]);
      rows.add(['OXRO platform fee (15%)', _inr(order.platformFee!)]);
      rows.add(['Fee GST (18%)', _inr(order.platformFeeGst!)]);
    } else {
      rows.add(['Recorded order amount', _inr(order.displayAmount)]);
    }

    return rows.map(
      (row) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 2),
        child: pw.Row(
          children: [
            pw.Expanded(
              child: pw.Text(
                row[0],
                style: const pw.TextStyle(fontSize: 6.2, color: _thermalMuted),
              ),
            ),
            pw.Text(
              row[1],
              style: pw.TextStyle(
                fontSize: 6.2,
                color: _thermalInk,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    ).toList();
  }

  static pw.Widget _thermalInfoRow(String label, String value) => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 1.5),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(
          width: 52,
          child: pw.Text(
            label,
            style: const pw.TextStyle(fontSize: 6, color: _thermalMuted),
          ),
        ),
        pw.Text(': ', style: const pw.TextStyle(fontSize: 6, color: _thermalMuted)),
        pw.Expanded(
          child: pw.Text(
            value,
            style: const pw.TextStyle(fontSize: 6, color: _thermalInk),
          ),
        ),
      ],
    ),
  );

  static pw.Widget _thermalDivider() => pw.Container(
    height: .7,
    color: PdfColors.grey700,
  );

  static double _thermalHeightMm(DeliveryOrderRecord order) {
    int wrappedLines(String text, int charactersPerLine) {
      final count = (text.length / charactersPerLine).ceil();
      return count < 1 ? 1 : count;
    }

    var height = 155.0;
    height += order.items.fold<double>(0, (total, item) {
      return total +
          10 +
          wrappedLines(item.name, 23) * 3.2 +
          (item.description.isEmpty ? 0 : wrappedLines(item.description, 27) * 2.5);
    });
    height += order.deliveryAddress.isEmpty
        ? 0
        : wrappedLines(order.deliveryAddress, 30) * 2.7;
    height += order.deliveryNote.isEmpty
        ? 0
        : wrappedLines(order.deliveryNote, 30) * 2.7;
    height += order.items.length * 1.8;
    return height.clamp(190.0, 620.0).toDouble();
  }

  static pw.Widget _smallText(String value) => pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 3),
    child: pw.Text(
      value,
      style: const pw.TextStyle(fontSize: 8, color: _muted),
    ),
  );

  static String _inr(num value) =>
      'INR ${value.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => ',')}';

  static String _amountInWords(int value) {
    const ones = [
      'Zero', 'One', 'Two', 'Three', 'Four', 'Five', 'Six', 'Seven',
      'Eight', 'Nine', 'Ten', 'Eleven', 'Twelve', 'Thirteen', 'Fourteen',
      'Fifteen', 'Sixteen', 'Seventeen', 'Eighteen', 'Nineteen',
    ];
    const tens = [
      '', '', 'Twenty', 'Thirty', 'Forty', 'Fifty', 'Sixty',
      'Seventy', 'Eighty', 'Ninety',
    ];

    String twoDigits(int number) => number < 20
        ? ones[number]
        : '${tens[number ~/ 10]}${number % 10 == 0 ? '' : ' ${ones[number % 10]}'}';

    String underThousand(int number) {
      final parts = <String>[];
      if (number >= 100) {
        parts.add('${ones[number ~/ 100]} Hundred');
        number %= 100;
      }
      if (number > 0) parts.add(twoDigits(number));
      return parts.join(' ');
    }

    if (value >= 100000) {
      final lakh = value ~/ 100000;
      final remainder = value % 100000;
      final thousands = remainder ~/ 1000;
      final units = remainder % 1000;
      return [
        '${underThousand(lakh)} Lakh',
        if (thousands > 0) '${underThousand(thousands)} Thousand',
        if (units > 0) underThousand(units),
      ].join(' ');
    }
    if (value >= 1000) {
      return '${underThousand(value ~/ 1000)} Thousand${value % 1000 == 0 ? '' : ' ${underThousand(value % 1000)}'}';
    }
    return underThousand(value);
  }
}
