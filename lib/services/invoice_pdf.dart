import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../data/mock_data.dart' show ContactInfo;
import '../models/order.dart';
import '../theme/app_theme.dart' show qar;
import 'download.dart';

/// The customer's invoice for a delivered order, laid out like the admin
/// panel's (A4, built-in Helvetica). The order number is the invoice number.
class InvoicePdf {
  InvoicePdf._();

  static const mime = 'application/pdf';
  static final _maroon = PdfColor.fromHex('#7A1F24');
  static final _maroonSoft = PdfColor.fromHex('#F5E8E8');
  static final _grey = PdfColor.fromHex('#675B5C');
  static final _line = PdfColor.fromHex('#E6E2D8');
  static final _zebra = PdfColor.fromHex('#FAF8F5');

  static String fileName(Order o) => 'AFLAH-Invoice-${o.id}.pdf';

  /// Downloads the invoice.
  static Future<void> download(Order o) async =>
      saveFile(await build(o), fileName(o), mime);

  /// Opens the invoice in a new browser tab. Call straight from a tap.
  static Future<void> view(Order o) async {
    final show = openFileLater(fileName(o), mime);
    show(await build(o));
  }

  static Future<pw.MemoryImage?> _logo() async {
    try {
      final data = await rootBundle.load('assets/images/aflah_logo.png');
      return pw.MemoryImage(data.buffer.asUint8List());
    } catch (_) {
      return null; // the invoice still builds without the logo
    }
  }

  /// Helvetica only covers Latin-1, so map typographic characters to ASCII.
  static String _s(Object? v) => '${v ?? ''}'
      .replaceAll(RegExp('[–—]'), '-')
      .replaceAll(RegExp('[•·]'), '|')
      .replaceAll(RegExp('[‘’]'), "'")
      .replaceAll(RegExp('[“”]'), '"')
      .replaceAll('×', 'x')
      .replaceAll(RegExp(r'[^\x00-\xFF]'), '');

  static pw.TextStyle _t(double size, {bool bold = false, PdfColor? color}) =>
      pw.TextStyle(
        fontSize: size,
        fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        color: color ?? PdfColors.black,
      );

  static String _date(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/'
      '${d.month.toString().padLeft(2, '0')}/${d.year}';

  static pw.Widget _kv(String k, String v, {bool bold = false}) => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 2),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          _s(k),
          style: _t(bold ? 12 : 9.5, bold: bold, color: bold ? null : _grey),
        ),
        pw.Text(_s(v), style: _t(bold ? 12 : 9.5, bold: bold)),
      ],
    ),
  );

  @visibleForTesting
  static Future<Uint8List> build(Order o) async {
    final logo = await _logo();
    final paid = o.paymentStatus == 'paid';
    final lineDisc = o.lineDiscountTotal > 0;
    final billTo = [
      if (o.businessName.isNotEmpty) o.businessName,
      o.customerName.isNotEmpty ? o.customerName : o.address.name,
      if (o.customerEmail.isNotEmpty) o.customerEmail,
      o.customerPhone.isNotEmpty ? o.customerPhone : o.address.phone,
    ];
    pw.Widget block(String title, List<String> lines) => pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(title.toUpperCase(), style: _t(8, bold: true, color: _maroon)),
        pw.SizedBox(height: 4),
        for (final l in lines)
          if (l.trim().isNotEmpty) pw.Text(_s(l), style: _t(9.5)),
      ],
    );

    final doc = pw.Document(
      title: 'Invoice ${o.id}',
      author: ContactInfo.company,
      theme: pw.ThemeData.withFont(
        base: pw.Font.helvetica(),
        bold: pw.Font.helveticaBold(),
      ),
    );
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        build: (ctx) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                if (logo != null) pw.Image(logo, height: 64),
                pw.SizedBox(width: 14),
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(ContactInfo.company, style: _t(11, bold: true)),
                      pw.Text(
                        'Doha, State of Qatar',
                        style: _t(9, color: _grey),
                      ),
                      pw.Text(
                        '${ContactInfo.email}  |  Tel ${ContactInfo.phone}',
                        style: _t(9, color: _grey),
                      ),
                      pw.Text(
                        'Mobile ${ContactInfo.mobile}',
                        style: _t(9, color: _grey),
                      ),
                    ],
                  ),
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      'INVOICE',
                      style: _t(20, bold: true, color: _maroon),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(_s(o.id), style: _t(10, bold: true)),
                    pw.Text(
                      'Date: ${_date(o.placedOn)}',
                      style: _t(9, color: _grey),
                    ),
                    pw.Text('Order: ${_s(o.id)}', style: _t(9, color: _grey)),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 18),
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                color: _maroonSoft,
                borderRadius: pw.BorderRadius.circular(6),
              ),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(child: block('Bill to', billTo)),
                  pw.Expanded(
                    child: block('Deliver to', [
                      o.address.name,
                      ...o.address.oneLine.split(', '),
                    ]),
                  ),
                  pw.Expanded(
                    child: block('Details', [
                      o.deliveryMethod,
                      o.paymentMethod,
                      'Payment: ${paid ? 'Paid' : 'Pending'}',
                      'Status: ${o.status.label}',
                    ]),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 16),
            pw.TableHelper.fromTextArray(
              headers: [
                '#',
                'Item',
                'Size',
                'SKU',
                'Qty',
                'Unit price',
                if (lineDisc) 'Discount',
                'Amount',
              ],
              data: [
                for (var i = 0; i < o.lines.length; i++)
                  [
                    '${i + 1}',
                    _s(o.lines[i].name),
                    _s(o.lines[i].variant),
                    _s(o.lines[i].sku),
                    '${o.lines[i].quantity}',
                    qar(o.lines[i].unitPrice),
                    if (lineDisc)
                      switch (o.lineDiscounts[i]) {
                        null => '-',
                        final d =>
                          d.label.endsWith('%')
                              ? '-${qar(d.amount)} (${d.label})'
                              : '-${qar(d.amount)}',
                      },
                    qar(o.lineNet(i)),
                  ],
              ],
              headerStyle: _t(8.5, bold: true, color: PdfColors.white),
              headerDecoration: pw.BoxDecoration(color: _maroon),
              cellStyle: _t(9),
              cellPadding: const pw.EdgeInsets.symmetric(
                horizontal: 5,
                vertical: 5,
              ),
              oddRowDecoration: pw.BoxDecoration(color: _zebra),
              border: pw.TableBorder(
                horizontalInside: pw.BorderSide(color: _line, width: 0.5),
                bottom: pw.BorderSide(color: _line, width: 0.5),
              ),
              columnWidths: {
                0: const pw.FixedColumnWidth(22),
                1: pw.FlexColumnWidth(lineDisc ? 3.4 : 4),
                2: const pw.FlexColumnWidth(1.4),
                3: pw.FlexColumnWidth(lineDisc ? 2.2 : 2.6),
                4: const pw.FixedColumnWidth(30),
                5: const pw.FlexColumnWidth(1.6),
                6: pw.FlexColumnWidth(lineDisc ? 2.2 : 1.6),
                if (lineDisc) 7: const pw.FlexColumnWidth(1.6),
              },
              cellAlignments: {
                4: pw.Alignment.center,
                5: pw.Alignment.centerRight,
                6: pw.Alignment.centerRight,
                if (lineDisc) 7: pw.Alignment.centerRight,
              },
            ),
            pw.SizedBox(height: 12),
            pw.Row(
              children: [
                pw.Spacer(flex: 3),
                pw.Expanded(
                  flex: 2,
                  child: pw.Column(
                    children: [
                      _kv('Subtotal (${o.itemCount} items)', qar(o.subtotal)),
                      if (o.lineDiscountTotal > 0)
                        _kv('Item discounts', '-${qar(o.lineDiscountTotal)}'),
                      if (o.orderDiscount case final d?)
                        _kv('Order discount (${d.label})', '-${qar(d.amount)}'),
                      _kv(
                        o.deliveryMethod,
                        o.shipping == 0 ? 'FREE' : qar(o.shipping),
                      ),
                      pw.Divider(color: _line),
                      _kv('Total (QAR)', qar(o.total), bold: true),
                      if (o.hasReturns) ...[
                        _kv(
                          'Returned items (${o.returnedUnits})',
                          '-${qar(o.returnedValue)}',
                        ),
                        _kv('Total after returns', qar(o.netTotal), bold: true),
                        if (o.refunded > 0) _kv('Refunded', qar(o.refunded)),
                      ],
                      if (o.isCredit) ...[
                        _kv('Payment', 'Credit ${o.creditTerms(_date)}'),
                        for (final s in o.settlements)
                          _kv(s.label(_date), '-${qar(s.amount)}'),
                        _kv(
                          o.balance > 0 ? 'Balance on credit' : 'Balance',
                          qar(o.balance),
                          bold: true,
                        ),
                        if (o.balance > 0)
                          if (o.creditDue case final due?)
                            _kv('Due by', _date(due), bold: true),
                      ],
                      if (o.hasDiscount)
                        _kv('You saved', qar(o.discountTotal), bold: true),
                      pw.SizedBox(height: 4),
                      pw.Align(
                        alignment: pw.Alignment.centerRight,
                        child: pw.Text(
                          paid
                              ? 'Paid in full - thank you.'
                              : o.isCredit && o.creditDue != null
                              ? '${qar(o.balance)} on credit, payable by '
                                    '${_date(o.creditDue!)}.'
                              : 'Amount due.',
                          style: _t(8.5, color: _grey),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            pw.Spacer(),
            pw.Divider(color: _line),
            pw.Text(
              'Thank you for shopping with AFLAH. Questions about this '
              'invoice? Write to ${ContactInfo.email}.',
              style: _t(8.5, color: _grey),
            ),
          ],
        ),
      ),
    );
    return doc.save();
  }
}
