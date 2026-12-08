import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/order.dart';
import '../services/invoice_pdf.dart';
import 'common.dart';

/// "View invoice" and "Download invoice" for a delivered order; nothing
/// before delivery.
class InvoiceButtons extends StatefulWidget {
  final Order order;
  const InvoiceButtons({super.key, required this.order});

  @override
  State<InvoiceButtons> createState() => _InvoiceButtonsState();
}

class _InvoiceButtonsState extends State<InvoiceButtons> {
  bool _busy = false;

  Future<void> _run(Future<void> Function(Order) action) async {
    setState(() => _busy = true);
    try {
      await action(widget.order);
    } catch (_) {
      if (mounted) {
        showToast(context, 'Could not create the invoice. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.order.hasInvoice) return const SizedBox.shrink();
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        OutlinedButton.icon(
          onPressed: _busy ? null : () => _run(InvoicePdf.view),
          icon: const Icon(LucideIcons.fileText, size: 16),
          label: const Text('View invoice'),
        ),
        OutlinedButton.icon(
          onPressed: _busy ? null : () => _run(InvoicePdf.download),
          icon: const Icon(LucideIcons.download, size: 16),
          label: const Text('Download invoice'),
        ),
      ],
    );
  }
}
