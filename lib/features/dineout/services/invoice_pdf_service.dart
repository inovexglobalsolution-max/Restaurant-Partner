import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../data/dineout_models.dart';

/// Creates either a formal A4 GST invoice or a continuous 80mm thermal slip.
class InvoicePdfService {
  static const _colorLogoAsset = 'assets/images/oxro_app_logo.png';
  static const _thermalLogoAsset = 'assets/images/oxro_app_logo_mono.png';

  static Future<Uint8List> build(
    InvoiceData data, {
    bool thermal = false,
  }) async {
    final logoBytes = await rootBundle.load(thermal ? _thermalLogoAsset : _colorLogoAsset);
    final logo = pw.MemoryImage(logoBytes.buffer.asUint8List());
    final document = pw.Document(
      title: 'OXRO Dine-Out Tax Invoice ${data.invoiceNo}',
      author: 'OXRO Partner • Royal Kitchens',
      subject: thermal ? '80mm Dine-Out Thermal Slip' : 'GST Tax Invoice',
    );

    if (thermal) {
      document.addPage(_thermalPage(data, logo));
    } else {
      document.addPage(_gstPage(data, logo));
    }

    return document.save();
  }

  static pw.Page _gstPage(InvoiceData data, pw.MemoryImage logo) {
    final summary = data.summary;
    final navy = PdfColor.fromHex('#071230');
    final blue = PdfColor.fromHex('#1D4ED8');
    final pale = PdfColor.fromHex('#EFF6FF');
    final green = PdfColor.fromHex('#137A4B');
    final paidColor = data.isPaid ? PdfColor.fromHex('#137A4B') : PdfColor.fromHex('#946200');

    return pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(34, 30, 34, 32),
      build: (context) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 18, vertical: 15),
            decoration: pw.BoxDecoration(color: navy, borderRadius: pw.BorderRadius.circular(9)),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Container(
                  width: 38,
                  height: 34,
                  padding: const pw.EdgeInsets.all(2),
                  decoration: pw.BoxDecoration(color: PdfColors.white, borderRadius: pw.BorderRadius.circular(4)),
                  child: pw.Image(logo, fit: pw.BoxFit.contain),
                ),
                pw.SizedBox(width: 14),
                pw.Expanded(
                  child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
                    pw.Text('TAX INVOICE', style: pw.TextStyle(color: PdfColors.white, fontSize: 15, fontWeight: pw.FontWeight.bold, letterSpacing: 1.2)),
                    pw.SizedBox(height: 5),
                    pw.Text(data.invoiceNo, style: const pw.TextStyle(color: PdfColors.blue100, fontSize: 9)),
                    pw.SizedBox(height: 2),
                    pw.Text(data.dateLabel, textAlign: pw.TextAlign.right, style: const pw.TextStyle(color: PdfColors.blue100, fontSize: 8)),
                    pw.SizedBox(height: 6),
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: pw.BoxDecoration(color: paidColor, borderRadius: pw.BorderRadius.circular(3)),
                      child: pw.Text(data.isPaid ? 'PAID' : 'UNPAID / DRAFT', style: pw.TextStyle(color: PdfColors.white, fontSize: 8, fontWeight: pw.FontWeight.bold)),
                    ),
                  ]),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 16),
          pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            pw.Expanded(child: _infoBlock('SUPPLIER / RESTAURANT', const [
              'Royal Kitchens',
              '42 Anna Salai, Teynampet',
              'Chennai - 600018',
              'GSTIN: 33AABCR4821K1Z9',
              'FSSAI: 12423002001482',
              'SAC: 996331 • State: Tamil Nadu (33)',
            ])),
            pw.SizedBox(width: 20),
            pw.Expanded(child: _infoBlock('BILLED TO', [
              data.guestName,
              'Table ${data.tableId} • ${data.guests} Guests',
              data.paymentMode,
              'Payment status: ${data.isPaid ? 'Paid' : 'Unpaid / Draft'}',
            ])),
          ]),
          pw.SizedBox(height: 17),
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 9, vertical: 8),
            decoration: pw.BoxDecoration(color: pale, border: pw.Border(bottom: pw.BorderSide(color: blue, width: .8))),
            child: pw.Row(children: [
              pw.Expanded(flex: 6, child: pw.Text('PARTICULARS', style: pw.TextStyle(color: navy, fontSize: 8, fontWeight: pw.FontWeight.bold, letterSpacing: .5))),
              pw.Expanded(flex: 1, child: pw.Text('QTY', textAlign: pw.TextAlign.center, style: pw.TextStyle(color: navy, fontSize: 8, fontWeight: pw.FontWeight.bold))),
              pw.Expanded(flex: 2, child: pw.Text('RATE', textAlign: pw.TextAlign.right, style: pw.TextStyle(color: navy, fontSize: 8, fontWeight: pw.FontWeight.bold))),
              pw.Expanded(flex: 2, child: pw.Text('AMOUNT', textAlign: pw.TextAlign.right, style: pw.TextStyle(color: navy, fontSize: 8, fontWeight: pw.FontWeight.bold))),
            ]),
          ),
          if (data.items.isNotEmpty)
            pw.Table(
              border: pw.TableBorder(horizontalInside: pw.BorderSide(color: PdfColors.grey300, width: .45), bottom: pw.BorderSide(color: PdfColors.grey400, width: .7)),
              columnWidths: {
                0: const pw.FlexColumnWidth(6),
                1: const pw.FlexColumnWidth(1),
                2: const pw.FlexColumnWidth(2),
                3: const pw.FlexColumnWidth(2),
              },
              children: data.items.map((item) => pw.TableRow(children: [
                _cell(item.name),
                _cell('${item.qty}', align: pw.TextAlign.center),
                _cell(_money(item.rate), align: pw.TextAlign.right),
                _cell(_money(item.total), bold: true, align: pw.TextAlign.right),
              ])).toList(),
            )
          else
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(color: pale, borderRadius: pw.BorderRadius.circular(5)),
              child: pw.Text(data.itemsSummary ?? 'Item details unavailable', style: const pw.TextStyle(fontSize: 9)),
            ),
          pw.SizedBox(height: 14),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.SizedBox(
              width: 290,
              child: pw.Column(children: [
                _totalRow('Regular Menu Total', _money(summary.regularTotal)),
                _totalRow('Menu & Dine-Out Discount (15%)', '- ${_money(summary.totalSavings)}', valueColor: green),
                _totalRow('Taxable Food Value', _money(summary.taxable), bold: true),
                _totalRow('CGST @ 2.5%', _money(summary.cgst)),
                _totalRow('SGST @ 2.5%', _money(summary.sgst)),
                _totalRow(_platformFeeLabel(summary.platformFee), _money(summary.platformFee)),
                _totalRow('GST on Platform Fee @ 18%', _money(summary.feeGst)),
                pw.Container(height: 1.2, color: navy, margin: const pw.EdgeInsets.symmetric(vertical: 8)),
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 11, vertical: 10),
                  decoration: pw.BoxDecoration(color: navy, borderRadius: pw.BorderRadius.circular(5)),
                  child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
                    pw.Text('GRAND TOTAL (INR)', style: pw.TextStyle(color: PdfColors.white, fontSize: 10, fontWeight: pw.FontWeight.bold)),
                    pw.Text(_money(summary.grandTotal), style: pw.TextStyle(color: PdfColors.white, fontSize: 14, fontWeight: pw.FontWeight.bold)),
                  ]),
                ),
                pw.SizedBox(height: 7),
                pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text('Amount in words: Rupees ${_amountWords(summary.grandTotal)} Only', style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700))),
              ]),
            ),
          ),
          pw.Spacer(),
          pw.Container(
            padding: const pw.EdgeInsets.only(top: 10),
            decoration: const pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(color: PdfColors.grey400, width: .6))),
            child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
              pw.Expanded(child: pw.Text('For Royal Kitchens • Computer-generated GST Tax Invoice • No signature required', style: const pw.TextStyle(fontSize: 7.5, color: PdfColors.grey700))),
              pw.Text('OXRO Partner', style: pw.TextStyle(fontSize: 8, color: navy, fontWeight: pw.FontWeight.bold)),
            ]),
          ),
          pw.SizedBox(height: 5),
          pw.Text('Sample legal and tax details. Verify restaurant registration, GSTIN, FSSAI and tax configuration before production use.', style: const pw.TextStyle(fontSize: 7, color: PdfColors.grey600)),
        ],
      ),
    );
  }

  static pw.Page _thermalPage(InvoiceData data, pw.MemoryImage logo) {
    final summary = data.summary;
    // Estimate a continuous roll length from the item count and wrapped names.
    final itemHeight = data.items.fold<double>(0, (total, item) {
      final wrappedLines = (item.name.length / 24).ceil().clamp(1, 4);
      return total + 8 + ((wrappedLines - 1) * 4.2);
    });
    final metaHeight = 22 + (data.guestName.length > 22 ? 5 : 0) + (data.dateLabel.length > 22 ? 5 : 0);
    final heightMm = (139 + itemHeight + metaHeight).clamp(155, 800).toDouble();
    final rollFormat = PdfPageFormat(
      80 * PdfPageFormat.mm,
      heightMm * PdfPageFormat.mm,
      marginAll: 4 * PdfPageFormat.mm,
    );

    return pw.Page(
      pageFormat: rollFormat,
      margin: const pw.EdgeInsets.all(0),
      build: (context) => pw.Container(
        width: 72 * PdfPageFormat.mm,
        padding: const pw.EdgeInsets.fromLTRB(4 * PdfPageFormat.mm, 4 * PdfPageFormat.mm, 4 * PdfPageFormat.mm, 4 * PdfPageFormat.mm),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Image(logo, width: 12 * PdfPageFormat.mm, height: 12 * PdfPageFormat.mm, fit: pw.BoxFit.contain),
                pw.SizedBox(width: 3 * PdfPageFormat.mm),
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('ROYAL KITCHENS', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, letterSpacing: .3)),
                      pw.SizedBox(height: 2),
                      pw.Text('42 Anna Salai, Teynampet, Chennai - 600018', style: const pw.TextStyle(fontSize: 5.8)),
                      pw.Text('GSTIN: 33AABCR4821K1Z9', style: const pw.TextStyle(fontSize: 5.8)),
                      pw.Text('FSSAI: 12423002001482 • SAC: 996331', style: const pw.TextStyle(fontSize: 5.6)),
                    ],
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 7),
            _thermalRule(),
            pw.SizedBox(height: 6),
            _thermalMeta('INVOICE', data.invoiceNo),
            _thermalMeta('TABLE', 'Table ${data.tableId} (${data.guests} Guests)'),
            _thermalMeta('DATE', data.dateLabel),
            _thermalMeta('GUEST', data.guestName),
            pw.SizedBox(height: 6),
            _thermalRule(),
            pw.SizedBox(height: 6),
            pw.Row(children: [
              pw.Expanded(child: pw.Text('ITEM x QTY', style: pw.TextStyle(fontSize: 6.5, fontWeight: pw.FontWeight.bold))),
              pw.Text('AMOUNT', style: pw.TextStyle(fontSize: 6.5, fontWeight: pw.FontWeight.bold)),
            ]),
            pw.SizedBox(height: 4),
            if (data.items.isNotEmpty)
              ...data.items.map((item) => _thermalItem(item))
            else
              pw.Text(data.itemsSummary ?? 'Item details unavailable', style: const pw.TextStyle(fontSize: 7)),
            pw.SizedBox(height: 6),
            _thermalRule(),
            pw.SizedBox(height: 6),
            _thermalTotal('REGULAR MENU TOTAL', _money(summary.regularTotal)),
            _thermalTotal('SAVINGS', '- ${_money(summary.totalSavings)}'),
            _thermalTotal('TAXABLE VALUE', _money(summary.taxable)),
            _thermalTotal('CGST @ 2.5%', _money(summary.cgst)),
            _thermalTotal('SGST @ 2.5%', _money(summary.sgst)),
            _thermalTotal('OXRO PLATFORM FEE', _money(summary.platformFee)),
            _thermalTotal('FEE GST @ 18%', _money(summary.feeGst)),
            pw.SizedBox(height: 6),
            _thermalRule(),
            pw.SizedBox(height: 6),
            pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
              pw.Text('GRAND TOTAL', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
              pw.Text(_money(summary.grandTotal), style: pw.TextStyle(fontSize: 10.5, fontWeight: pw.FontWeight.bold)),
            ]),
            pw.SizedBox(height: 5),
            pw.Text('Rupees ${_amountWords(summary.grandTotal)} Only', style: const pw.TextStyle(fontSize: 6.2, color: PdfColors.grey700)),
            pw.SizedBox(height: 7),
            pw.Center(
              child: pw.Container(
                padding: const pw.EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.black, width: .8)),
                child: pw.Text(
                  data.isPaid ? data.paymentMode.toUpperCase() : _paymentStamp(data),
                  textAlign: pw.TextAlign.center,
                  style: pw.TextStyle(fontSize: 6.5, fontWeight: pw.FontWeight.bold, color: PdfColors.black),
                ),
              ),
            ),
            pw.SizedBox(height: 7),
            pw.Center(child: pw.Text('*** TABLE COPY • THANK YOU ***', style: pw.TextStyle(fontSize: 6.5, fontWeight: pw.FontWeight.bold))),
            pw.SizedBox(height: 3),
            pw.Center(child: pw.Text('Thank you for dining at Royal Kitchens!', textAlign: pw.TextAlign.center, style: const pw.TextStyle(fontSize: 6.2))),
            pw.SizedBox(height: 3),
            pw.Center(child: pw.Text('Powered by OXRO Partner', style: const pw.TextStyle(fontSize: 5.8, color: PdfColors.grey600))),
          ],
        ),
      ),
    );
  }

  static pw.Widget _infoBlock(String heading, List<String> lines) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(heading, style: pw.TextStyle(color: PdfColors.grey700, fontSize: 7.5, fontWeight: pw.FontWeight.bold, letterSpacing: .8)),
          pw.SizedBox(height: 5),
          ...lines.map((line) => pw.Padding(padding: const pw.EdgeInsets.only(bottom: 3), child: pw.Text(line, style: const pw.TextStyle(fontSize: 8.5, lineSpacing: 1.5)))),
        ],
      );

  static pw.Widget _cell(String value, {bool bold = false, pw.TextAlign align = pw.TextAlign.left}) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: pw.Text(value, textAlign: align, style: pw.TextStyle(fontSize: 8, fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal, color: PdfColors.grey900)),
      );

  static pw.Widget _totalRow(String label, String value, {PdfColor? valueColor, bool bold = false}) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 3.2),
        child: pw.Row(children: [
          pw.Expanded(child: pw.Text(label, style: pw.TextStyle(fontSize: 8.2, fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal, color: PdfColors.grey800))),
          pw.Text(value, style: pw.TextStyle(fontSize: 8.2, fontWeight: pw.FontWeight.bold, color: valueColor ?? PdfColors.grey900)),
        ]),
      );

  static pw.Widget _thermalRule() => pw.Container(
        width: double.infinity,
        height: .55,
        color: PdfColors.grey700,
      );

  static pw.Widget _thermalMeta(String label, String value) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 2.5),
        child: pw.Row(children: [
          pw.SizedBox(width: 46, child: pw.Text('$label:', style: const pw.TextStyle(fontSize: 6.2, color: PdfColors.grey700))),
          pw.Expanded(child: pw.Text(value, textAlign: pw.TextAlign.right, style: pw.TextStyle(fontSize: 6.5, fontWeight: pw.FontWeight.bold))),
        ]),
      );

  static pw.Widget _thermalItem(OrderLine item) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 3.5),
        child: pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Expanded(child: pw.Text('${item.qty}x ${item.name}', style: const pw.TextStyle(fontSize: 6.6, lineSpacing: 1.2))),
          pw.SizedBox(width: 5),
          pw.Text(_money(item.total), style: pw.TextStyle(fontSize: 6.6, fontWeight: pw.FontWeight.bold)),
        ]),
      );

  static pw.Widget _thermalTotal(String label, String value) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 3),
        child: pw.Row(children: [
          pw.Expanded(child: pw.Text(label, style: const pw.TextStyle(fontSize: 6.3, color: PdfColors.grey700))),
          pw.Text(value, style: pw.TextStyle(fontSize: 6.5, fontWeight: pw.FontWeight.bold, color: PdfColors.black)),
        ]),
      );

  static String _money(int value) => 'Rs. ${value.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',')}';

  static String _platformFeeLabel(int fee) {
    if (fee == 0) return 'OXRO Platform Fee (Not Charged)';
    if (fee == 5) return 'OXRO Platform Fee (Flat Rs. 5)';
    return 'OXRO Platform Fee (Historical Record)';
  }

  static String _paymentStamp(InvoiceData data) {
    if (data.isPaid) return data.paymentMode.toUpperCase();
    if (data.paymentMode.toLowerCase().contains('sent')) return 'PAYMENT REQUEST SENT • PENDING';
    return 'UNPAID • AWAITING PAYMENT REQUEST';
  }

  static String _amountWords(int value) {
    const ones = ['', 'One', 'Two', 'Three', 'Four', 'Five', 'Six', 'Seven', 'Eight', 'Nine', 'Ten', 'Eleven', 'Twelve', 'Thirteen', 'Fourteen', 'Fifteen', 'Sixteen', 'Seventeen', 'Eighteen', 'Nineteen'];
    const tens = ['', '', 'Twenty', 'Thirty', 'Forty', 'Fifty', 'Sixty', 'Seventy', 'Eighty', 'Ninety'];
    String two(int number) => number < 20 ? ones[number] : '${tens[number ~/ 10]}${number % 10 == 0 ? '' : ' ${ones[number % 10]}'}';
    String underThousand(int number) {
      final parts = <String>[];
      if (number >= 100) {
        parts.add('${ones[number ~/ 100]} Hundred');
        number %= 100;
      }
      if (number > 0) parts.add(two(number));
      return parts.join(' ');
    }

    if (value <= 0) return 'Zero';
    var remaining = value;
    final parts = <String>[];
    if (remaining >= 100000) {
      parts.add('${underThousand(remaining ~/ 100000)} Lakh');
      remaining %= 100000;
    }
    if (remaining >= 1000) {
      parts.add('${underThousand(remaining ~/ 1000)} Thousand');
      remaining %= 1000;
    }
    if (remaining > 0) parts.add(underThousand(remaining));
    return parts.join(' ');
  }
}
