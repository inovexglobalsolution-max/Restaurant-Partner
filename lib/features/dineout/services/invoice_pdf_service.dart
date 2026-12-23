import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../data/dineout_models.dart';

class InvoicePdfService {
  static Future<Uint8List> build(InvoiceData data) async {
    final document = pw.Document();
    final navy = PdfColor.fromHex('#071230');
    final blue = PdfColor.fromHex('#1D4ED8');
    final pale = PdfColor.fromHex('#EFF6FF');
    final summary = data.summary;

    document.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(34),
      footer: (context) => pw.Container(
        alignment: pw.Alignment.center,
        margin: const pw.EdgeInsets.only(top: 18),
        child: pw.Text('Thank you for dining with Royal Kitchens  \u2022  OXRO Partner', style: pw.TextStyle(fontSize: 8, color: PdfColors.grey600)),
      ),
      build: (context) => [
        pw.Container(
          padding: const pw.EdgeInsets.all(20),
          decoration: pw.BoxDecoration(color: navy, borderRadius: pw.BorderRadius.circular(12)),
          child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
              pw.Text('OXRO', style: pw.TextStyle(color: PdfColors.white, fontSize: 22, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 3),
              pw.Text('ROYAL KITCHENS', style: pw.TextStyle(color: PdfColors.white, fontSize: 12, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 3),
              pw.Text('Restaurant Tax Invoice', style: const pw.TextStyle(color: PdfColors.blue100, fontSize: 9)),
            ]),
            pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
              pw.Text('TAX INVOICE', style: pw.TextStyle(color: PdfColors.white, fontSize: 13, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 5),
              pw.Text(data.invoiceNo, style: const pw.TextStyle(color: PdfColors.blue100, fontSize: 9)),
              pw.Text(data.dateLabel, style: const pw.TextStyle(color: PdfColors.blue100, fontSize: 8)),
            ]),
          ]),
        ),
        pw.SizedBox(height: 18),
        pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Expanded(child: _infoBlock('BILL TO', [data.guestName, 'Table ${data.tableId}  \u2022  ${data.guests} guests', data.paymentMode])),
          pw.SizedBox(width: 18),
          pw.Expanded(child: _infoBlock('RESTAURANT DETAILS', ['Royal Kitchens', 'GSTIN: Not configured', 'Tax details are demo values'])),
        ]),
        pw.SizedBox(height: 22),
        pw.Text('ITEMIZED SUMMARY', style: pw.TextStyle(color: navy, fontSize: 10, fontWeight: pw.FontWeight.bold, letterSpacing: 1)),
        pw.SizedBox(height: 8),
        pw.Table(
          border: pw.TableBorder(horizontalInside: pw.BorderSide(color: PdfColors.grey300, width: .5), bottom: pw.BorderSide(color: PdfColors.grey400, width: .8)),
          columnWidths: {0: const pw.FlexColumnWidth(5), 1: const pw.FlexColumnWidth(1), 2: const pw.FlexColumnWidth(2), 3: const pw.FlexColumnWidth(2)},
          children: [
            pw.TableRow(decoration: pw.BoxDecoration(color: pale), children: [
              _cell('Item', bold: true), _cell('Qty', bold: true, align: pw.TextAlign.center), _cell('Rate', bold: true, align: pw.TextAlign.right), _cell('Amount', bold: true, align: pw.TextAlign.right),
            ]),
            ...data.items.map((item) => pw.TableRow(children: [
              _cell(item.name), _cell('${item.qty}', align: pw.TextAlign.center), _cell('Rs. ${item.rate}', align: pw.TextAlign.right), _cell('Rs. ${item.total}', align: pw.TextAlign.right),
            ])),
          ],
        ),
        pw.SizedBox(height: 18),
        pw.Align(alignment: pw.Alignment.centerRight, child: pw.SizedBox(width: 255, child: pw.Column(children: [
          _totalRow('Regular menu total', 'Rs. ${summary.regularTotal}'),
          _totalRow('Menu savings', '- Rs. ${summary.menuSavings}', valueColor: PdfColors.green700),
          _totalRow('Subtotal', 'Rs. ${summary.subtotal}'),
          _totalRow('Dine-Out offer discount', '- Rs. ${summary.offerDiscount}', valueColor: PdfColors.green700),
          _totalRow('Taxable value', 'Rs. ${summary.taxable}'),
          _totalRow('CGST (2.5%)', 'Rs. ${summary.cgst}'),
          _totalRow('SGST (2.5%)', 'Rs. ${summary.sgst}'),
          _totalRow('OXRO platform fee (5%)', 'Rs. ${summary.platformFee}'),
          _totalRow('GST on platform fee (18%)', 'Rs. ${summary.feeGst}'),
          pw.Container(height: 1, color: blue, margin: const pw.EdgeInsets.symmetric(vertical: 8)),
          pw.Container(padding: const pw.EdgeInsets.all(10), decoration: pw.BoxDecoration(color: navy, borderRadius: pw.BorderRadius.circular(7)), child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
            pw.Text('GRAND TOTAL', style: pw.TextStyle(color: PdfColors.white, fontSize: 11, fontWeight: pw.FontWeight.bold)),
            pw.Text('Rs. ${summary.grandTotal}', style: pw.TextStyle(color: PdfColors.white, fontSize: 15, fontWeight: pw.FontWeight.bold)),
          ])),
          pw.SizedBox(height: 5),
          pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text('Total savings: Rs. ${summary.totalSavings}', style: pw.TextStyle(color: PdfColors.green700, fontSize: 9, fontWeight: pw.FontWeight.bold))),
        ]))),
        pw.SizedBox(height: 25),
        pw.Container(padding: const pw.EdgeInsets.all(12), decoration: pw.BoxDecoration(color: PdfColors.grey100, borderRadius: pw.BorderRadius.circular(7)), child: pw.Text('This is a demo invoice generated by the OXRO Partner frontend. Confirm your restaurant GSTIN, tax rules and statutory invoice fields before production use.', style: const pw.TextStyle(color: PdfColors.grey700, fontSize: 8))),
      ],
    ));
    return document.save();
  }

  static pw.Widget _infoBlock(String heading, List<String> lines) => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
    pw.Text(heading, style: pw.TextStyle(color: PdfColors.grey700, fontSize: 8, fontWeight: pw.FontWeight.bold, letterSpacing: 1)),
    pw.SizedBox(height: 6),
    ...lines.map((line) => pw.Padding(padding: const pw.EdgeInsets.only(bottom: 3), child: pw.Text(line, style: const pw.TextStyle(fontSize: 9)))),
  ]);

  static pw.Widget _cell(String value, {bool bold = false, pw.TextAlign align = pw.TextAlign.left}) => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(horizontal: 7, vertical: 9),
    child: pw.Text(value, textAlign: align, style: pw.TextStyle(fontSize: 8.5, fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal, color: PdfColors.grey900)),
  );

  static pw.Widget _totalRow(String label, String value, {PdfColor? valueColor}) => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 3),
    child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
      pw.Expanded(child: pw.Text(label, style: const pw.TextStyle(fontSize: 8.5, color: PdfColors.grey800))),
      pw.Text(value, style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: valueColor ?? PdfColors.grey900)),
    ]),
  );
}

