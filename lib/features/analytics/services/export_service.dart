import 'dart:convert';
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:flutter/services.dart' show rootBundle;
import 'package:printing/printing.dart';

import 'export_file_saver.dart';

import '../data/analytics_data.dart';
import '../data/settlement.dart';

class ExportService {
  static String _currencyForPdf(String value) => value.replaceAll('₹', 'INR ');

  static Future<String?> saveAnalyticsPdf({
    required String rangeLabel,
    required AnalyticsPeriodData data,
    required List<TopDish> dishes,
    required String metric,
  }) async {
    final document = pw.Document();
    final logo = await _loadLogo();
    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          _pdfHeader('OXRO PARTNER', 'Analytics Report', logo: logo),
          pw.SizedBox(height: 8),
          pw.Text('Report period: $rangeLabel'),
          pw.SizedBox(height: 16),
          pw.Table.fromTextArray(
            headerDecoration: const pw.BoxDecoration(color: PdfColors.blue900),
            headerStyle: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold),
            data: [
              ['Metric', 'Value'],
              ['Gross revenue', _currencyForPdf(data.salesTotal)],
              ['Orders', data.orders],
              ['Average basket', _currencyForPdf(data.averageBasket)],
              ['Preparation speed', data.prepSpeed],
              ['Growth', data.delta],
              ['Selected chart metric', metric.toUpperCase()],
            ],
          ),
          pw.SizedBox(height: 20),
          pw.Text('Top performing dishes', style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 8),
          pw.Table.fromTextArray(
            headerDecoration: const pw.BoxDecoration(color: PdfColors.blueGrey100),
            data: [
              ['Dish', 'Revenue', 'Orders', 'Revenue share'],
              ...dishes.map((dish) => [dish.name, _currencyForPdf(dish.revenue), '${dish.orders}', '${dish.share}%']),
            ],
          ),
          pw.SizedBox(height: 20),
          pw.Text('This report contains demonstration data from the OXRO Partner UI.', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
        ],
      ),
    );
    return _saveBytes(
      name: 'OXRO_Analytics_${_safeName(rangeLabel)}',
      bytes: await document.save(),
      extension: 'pdf',
      mimeType: 'application/pdf',
    );
  }

  static Future<String?> saveAnalyticsCsv({
    required String rangeLabel,
    required AnalyticsPeriodData data,
    required List<TopDish> dishes,
  }) async {
    final rows = <List<String>>[
      ['OXRO Partner Analytics Report'],
      ['Period', rangeLabel],
      ['Gross Revenue', data.salesTotal],
      ['Orders', data.orders],
      ['Average Basket', data.averageBasket],
      ['Preparation Speed', data.prepSpeed],
      ['Growth', data.delta],
      [],
      ['Top Performing Dishes'],
      ['Dish', 'Revenue', 'Orders', 'Revenue Share'],
      ...dishes.map((d) => [d.name, d.revenue, '${d.orders}', '${d.share}%']),
    ];
    return _saveBytes(
      name: 'OXRO_Analytics_${_safeName(rangeLabel)}',
      bytes: Uint8List.fromList(utf8.encode(_csv(rows))),
      extension: 'csv',
      mimeType: 'text/csv',
    );
  }

  static Future<String?> savePayoutPdf({
    required String rangeLabel,
    required List<Settlement> payouts,
  }) async {
    final bytes = await buildPayoutPdfBytes(rangeLabel: rangeLabel, payouts: payouts);
    return _saveBytes(
      name: 'OXRO_Payout_Statement_${_safeName(rangeLabel)}',
      bytes: bytes,
      extension: 'pdf',
      mimeType: 'application/pdf',
    );
  }

  /// Exposed separately so the PDF document can be verified in unit tests.
  static Future<Uint8List> buildPayoutPdfBytes({
    required String rangeLabel,
    required List<Settlement> payouts,
  }) async {
    final document = pw.Document();
    final logo = await _loadLogo();
    final gross = payouts.fold<int>(0, (sum, payout) => sum + _parseInr(payout.gross));
    final fees = payouts.fold<int>(0, (sum, payout) => sum + _parseInr(payout.commission));
    final taxAndTds = payouts.fold<int>(0, (sum, payout) => sum + _parseInr(payout.gst));
    final net = payouts.fold<int>(0, (sum, payout) => sum + payout.netNumber);
    final orderCount = payouts.fold<int>(0, (sum, payout) => sum + payout.orderCount);
    final paidCount = payouts.where((payout) => payout.isPaid).length;
    final pendingCount = payouts.length - paidCount;
    final generatedAt = DateTime.now();
    final generatedLabel = '${generatedAt.day.toString().padLeft(2, '0')} ${_monthName(generatedAt.month)} ${generatedAt.year}, ${generatedAt.hour.toString().padLeft(2, '0')}:${generatedAt.minute.toString().padLeft(2, '0')}';

    final payoutRows = <List<String>>[
      ['Payout / UTR', 'Date / Settlement period', 'Status', 'Orders', 'Gross', 'OXRO fee', 'GST & TDS', 'Net payout'],
      ...payouts.map((payout) => [
        '${payout.id}\n${payout.utr}',
        '${payout.payoutDate}\n${payout.dateRange}',
        payout.isPaid ? 'Paid' : 'Pending',
        '${payout.orderCount}',
        _currencyForPdf(payout.gross),
        _currencyForPdf(payout.commission),
        _currencyForPdf(payout.gst),
        _currencyForPdf(payout.net),
      ]),
      [
        'TOTAL',
        '',
        '',
        '$orderCount',
        'INR ${_formatNumber(gross)}',
        '-INR ${_formatNumber(fees)}',
        '-INR ${_formatNumber(taxAndTds)}',
        'INR ${_formatNumber(net)}',
      ],
    ];

    final orderRows = <List<String>>[
      ['Order ID', 'Channel / Time', 'Items', 'Gross', 'Fee', 'Net'],
      ...[
        for (final payout in payouts)
          for (final order in payout.orders)
            [order.id, '${order.channel}\n${order.time}', order.items, _currencyForPdf(order.gross), _currencyForPdf(order.fee), _currencyForPdf(order.net)],
      ],
    ];

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(30, 28, 30, 34),
        header: (context) => context.pageNumber == 1
            ? pw.SizedBox()
            : pw.Container(
                alignment: pw.Alignment.centerLeft,
                padding: const pw.EdgeInsets.only(bottom: 8),
                child: pw.Text('OXRO PARTNER  •  PAYOUT STATEMENT  •  $rangeLabel', style: pw.TextStyle(fontSize: 8, color: PdfColors.blueGrey700, fontWeight: pw.FontWeight.bold)),
              ),
        footer: (context) => pw.Container(
          alignment: pw.Alignment.center,
          margin: const pw.EdgeInsets.only(top: 10),
          child: pw.Text('OXRO Partner • Computer-generated statement • Page ${context.pageNumber} of ${context.pagesCount}', style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600)),
        ),
        build: (context) => [
          _pdfHeader('OXRO PARTNER', 'Payout & Bank Statement', logo: logo),
          pw.SizedBox(height: 12),
          pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            pw.Expanded(child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
              pw.Text('ROYAL KITCHENS', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
              pw.SizedBox(height: 3),
              pw.Text('Restaurant Partner Payout Statement', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
            ])),
            pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
              pw.Text('STATEMENT PERIOD', style: pw.TextStyle(fontSize: 7, color: PdfColors.grey700, fontWeight: pw.FontWeight.bold)),
              pw.Text(rangeLabel, style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 3),
              pw.Text('Generated: $generatedLabel', style: const pw.TextStyle(fontSize: 7.5, color: PdfColors.grey700)),
            ]),
          ]),
          pw.SizedBox(height: 10),
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: pw.BoxDecoration(color: PdfColors.grey100, borderRadius: pw.BorderRadius.circular(6), border: pw.Border.all(color: PdfColors.grey300)),
            child: pw.Row(children: [
              pw.Expanded(child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [pw.Text('SETTLEMENT BANK', style: pw.TextStyle(fontSize: 7, color: PdfColors.grey700, fontWeight: pw.FontWeight.bold)), pw.SizedBox(height: 3), pw.Text('HDFC Bank  •••• 2740', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold))])),
              pw.Expanded(child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [pw.Text('PAYOUT RECORDS', style: pw.TextStyle(fontSize: 7, color: PdfColors.grey700, fontWeight: pw.FontWeight.bold)), pw.SizedBox(height: 3), pw.Text('${payouts.length} total  •  $paidCount paid  •  $pendingCount pending', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold))])),
              pw.Expanded(child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [pw.Text('ORDERS INCLUDED', style: pw.TextStyle(fontSize: 7, color: PdfColors.grey700, fontWeight: pw.FontWeight.bold)), pw.SizedBox(height: 3), pw.Text('$orderCount', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold))])),
            ]),
          ),
          pw.SizedBox(height: 13),
          pw.Text('PAYOUT SUMMARY', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
          pw.SizedBox(height: 6),
          pw.Table.fromTextArray(
            border: pw.TableBorder.all(color: PdfColors.grey300, width: .5),
            cellPadding: const pw.EdgeInsets.symmetric(horizontal: 7, vertical: 6),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.blue900),
            headerStyle: pw.TextStyle(color: PdfColors.white, fontSize: 8, fontWeight: pw.FontWeight.bold),
            cellStyle: const pw.TextStyle(fontSize: 8.5),
            data: [
              ['Description', 'Amount (INR)'],
              ['Total order sales / Gross', _formatNumber(gross)],
              ['Less: OXRO platform fee', '-${_formatNumber(fees)}'],
              ['Less: GST & TDS', '-${_formatNumber(taxAndTds)}'],
              ['Net payout to bank', _formatNumber(net)],
            ],
          ),
          pw.SizedBox(height: 13),
          pw.Text('PAYOUT TRANSACTIONS', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
          pw.SizedBox(height: 6),
          if (payouts.isEmpty)
            pw.Container(padding: const pw.EdgeInsets.all(12), decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey300)), child: pw.Text('No payout records found for the selected period.', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)))
          else
            pw.Table.fromTextArray(
              border: pw.TableBorder.all(color: PdfColors.grey300, width: .45),
              cellPadding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 5),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.blue900),
              headerStyle: pw.TextStyle(color: PdfColors.white, fontSize: 7, fontWeight: pw.FontWeight.bold),
              cellStyle: const pw.TextStyle(fontSize: 6.8),
              cellAlignment: pw.Alignment.centerLeft,
              data: payoutRows,
            ),
          pw.SizedBox(height: 13),
          if (payouts.any((payout) => payout.orders.isNotEmpty)) ...[
            pw.Text('ORDER-LEVEL REFERENCE', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
            pw.SizedBox(height: 6),
            pw.Table.fromTextArray(
              border: pw.TableBorder.all(color: PdfColors.grey300, width: .45),
              cellPadding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 5),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.blueGrey100),
              headerStyle: pw.TextStyle(fontSize: 7, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900),
              cellStyle: const pw.TextStyle(fontSize: 7),
              data: orderRows,
            ),
            pw.SizedBox(height: 5),
            pw.Text('Note: Order-level rows are the sample order entries currently available in this demo dataset. Payout totals above use the complete settlement totals shown in the app.', style: const pw.TextStyle(fontSize: 7.5, color: PdfColors.grey700)),
          ],
          pw.SizedBox(height: 12),
          pw.Container(
            padding: const pw.EdgeInsets.all(9),
            decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey300), borderRadius: pw.BorderRadius.circular(5)),
            child: pw.Text('This is a computer-generated OXRO Partner payout statement. Please retain the UTR / bank reference for reconciliation. For payout queries, contact OXRO Partner Support from the app.', style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
          ),
        ],
      ),
    );
    return document.save();
  }

  static Future<String?> saveReceiptPdf(Settlement payout) async {
    final document = await _payoutReceiptDocument(payout);
    return _saveBytes(
      name: 'OXRO_Receipt_${payout.id}',
      bytes: await document.save(),
      extension: 'pdf',
      mimeType: 'application/pdf',
    );
  }

  static Future<void> printPayoutReceipt(Settlement payout) async {
    final document = await _payoutReceiptDocument(payout);
    await Printing.layoutPdf(
      name: 'OXRO_Receipt_${payout.id}.pdf',
      onLayout: (_) async => document.save(),
    );
  }

  static Future<pw.Document> _payoutReceiptDocument(Settlement payout) async {
    final document = pw.Document();
    final logo = await _loadLogo();
    document.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            _pdfHeader('OXRO PARTNER', 'Payout Receipt', logo: logo),
            pw.SizedBox(height: 12),
            pw.Text(payout.id, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            pw.Text(payout.dateRange),
            pw.Text('Bank: HDFC •••• 2740'),
            pw.SizedBox(height: 18),
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(16),
              decoration: pw.BoxDecoration(color: PdfColors.blue50, borderRadius: pw.BorderRadius.circular(8)),
              child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
                pw.Text('NET PAYOUT', style: pw.TextStyle(fontSize: 10, color: PdfColors.blueGrey700, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 5),
                pw.Text(_currencyForPdf(payout.net), style: pw.TextStyle(fontSize: 24, color: PdfColors.blue900, fontWeight: pw.FontWeight.bold)),
                pw.Text(payout.isPaid ? 'Paid to Bank' : 'Scheduled'),
              ]),
            ),
            pw.SizedBox(height: 18),
            pw.Table.fromTextArray(
              data: [
                ['Description', 'Amount'],
                ['Total Order Sales', _currencyForPdf(payout.gross)],
                ['OXRO Fee', _currencyForPdf(payout.commission)],
                ['GST & TDS', _currencyForPdf(payout.gst)],
                ['Net Payout', _currencyForPdf(payout.net)],
              ],
              headerDecoration: const pw.BoxDecoration(color: PdfColors.blue900),
              headerStyle: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 18),
            pw.Text('UTR / Bank reference: ${payout.utr}'),
            pw.Text('Orders in payout: ${payout.orderCount}'),
            pw.SizedBox(height: 20),
            pw.Text('Order samples', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 8),
            pw.Table.fromTextArray(
              data: [
                ['Order', 'Items', 'Gross', 'Fee', 'Net'],
                ...payout.orders.map((o) => [o.id, o.items, o.gross, o.fee, o.net]),
              ],
            ),
            pw.Spacer(),
            pw.Text('This is a computer-generated demonstration receipt.', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
          ],
        ),
      ),
    );
    return document;
  }

  static Future<pw.MemoryImage?> _loadLogo() async {
    try {
      final data = await rootBundle.load('assets/images/oxro_app_logo.png');
      return pw.MemoryImage(data.buffer.asUint8List());
    } catch (_) {
      return null;
    }
  }

  static pw.Widget _pdfHeader(String brand, String heading, {pw.MemoryImage? logo}) =>
      pw.Container(
        padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: pw.BoxDecoration(
          color: PdfColors.blue900,
          borderRadius: pw.BorderRadius.circular(8),
        ),
        child: pw.Row(
          children: [
            if (logo != null)
              pw.Container(
                width: 44,
                height: 44,
                padding: const pw.EdgeInsets.all(2),
                decoration: pw.BoxDecoration(
                  color: PdfColors.white,
                  borderRadius: pw.BorderRadius.circular(5),
                ),
                child: pw.Image(logo, fit: pw.BoxFit.contain),
              )
            else
              pw.Text(
                brand,
                style: pw.TextStyle(
                  fontSize: 13,
                  color: PdfColors.white,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            if (logo != null) ...[
              pw.SizedBox(width: 9),
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  mainAxisAlignment: pw.MainAxisAlignment.center,
                  children: [
                    pw.Text(brand, style: pw.TextStyle(fontSize: 10, color: PdfColors.white, fontWeight: pw.FontWeight.bold)),
                    pw.SizedBox(height: 2),
                    pw.Text('Restaurant Partner', style: const pw.TextStyle(fontSize: 7, color: PdfColors.blue100)),
                  ],
                ),
              ),
            ],
            pw.Spacer(),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text(
                  heading,
                  textAlign: pw.TextAlign.right,
                  style: pw.TextStyle(
                    fontSize: 15,
                    color: PdfColors.white,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      );

  static int _parseInr(String value) =>
      int.tryParse(value.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

  static String _formatNumber(int value) => value
      .toString()
      .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => ',');

  static String _monthName(int month) => const [
        '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
      ][month];

  static String _safeName(String value) => value
      .replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');

  static String _csv(List<List<String>> rows) => rows.map((row) => row.map((cell) {
        final escaped = cell.replaceAll('"', '""');
        return '"$escaped"';
      }).join(',')).join('\r\n');

  static Future<String?> _saveBytes({
    required String name,
    required Uint8List bytes,
    required String extension,
    required String mimeType,
  }) {
    return saveExportFile(
      name: name,
      bytes: bytes,
      extension: extension,
      mimeType: mimeType,
    );
  }
}
