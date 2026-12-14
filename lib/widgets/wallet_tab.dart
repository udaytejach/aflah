import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/order.dart';
import '../theme/app_theme.dart';
import 'common.dart';

const _red = Color(0xFFB91C1C);
const _amber = Color(0xFFB45309);
const _green = Color(0xFF15803D);

/// What the customer owes on credit orders: the outstanding total, each
/// delivered order still to pay with its credit date, and payments made.
class WalletTab extends StatelessWidget {
  const WalletTab({super.key, required this.orders, this.now});

  /// The signed-in customer's orders.
  final List<Order> orders;

  /// For tests; today otherwise.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final today = now ?? DateTime.now();
    final credit = [
      for (final o in orders)
        if (o.isCredit && !o.status.isVoid) o,
    ];
    final owing = [
      for (final o in credit)
        if (o.outstanding > 0) o,
    ]..sort((a, b) => a.creditDue!.compareTo(b.creditDue!));
    final upcoming = [
      for (final o in credit)
        if (o.status != OrderStatus.delivered && o.balance > 0) o,
    ];
    final settled = [
      for (final o in credit)
        if (o.status == OrderStatus.delivered && o.balance == 0) o,
    ];
    final total = owing.fold(0.0, (s, o) => s + o.outstanding);
    final overdue = owing
        .where((o) => o.isOverdue(today))
        .fold(0.0, (s, o) => s + o.outstanding);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Wallet', style: AppText.serif(24)),
        const SizedBox(height: 16),
        SurfaceCard(
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(LucideIcons.wallet, color: AppColors.primary),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Outstanding amount',
                      style: AppText.sans(13, color: AppColors.textSecondary),
                    ),
                    Text(
                      qar(total),
                      style: AppText.sans(26, weight: FontWeight.w800),
                    ),
                    if (overdue > 0)
                      Text(
                        '${qar(overdue)} is past its credit date',
                        style: AppText.sans(
                          13,
                          weight: FontWeight.w700,
                          color: _red,
                        ),
                      )
                    else if (owing.isNotEmpty)
                      Text(
                        'Next payment due ${formatDate(owing.first.creditDue!)}',
                        style: AppText.sans(13, color: AppColors.textSecondary),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        if (credit.isEmpty)
          Text(
            'You have no credit orders. When AFLAH delivers an order on '
            'credit, the amount to pay and its due date appear here.',
            style: AppText.sans(14, color: AppColors.textSecondary),
          ),
        if (owing.isNotEmpty) ...[
          Text('To pay', style: AppText.sans(16, weight: FontWeight.w800)),
          const SizedBox(height: 10),
          for (final o in owing) _CreditCard(order: o, now: today),
        ],
        if (upcoming.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(
            'On credit, not delivered yet',
            style: AppText.sans(16, weight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          for (final o in upcoming) _CreditCard(order: o, now: today),
        ],
        if (settled.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text('Paid', style: AppText.sans(16, weight: FontWeight.w800)),
          const SizedBox(height: 10),
          for (final o in settled) _CreditCard(order: o, now: today),
        ],
      ],
    );
  }
}

class _CreditCard extends StatelessWidget {
  const _CreditCard({required this.order, required this.now});
  final Order order;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final o = order;
    final due = o.creditDue;
    final late = o.daysOverdue(now);
    final (label, color) = o.balance == 0
        ? ('Paid', _green)
        : o.status != OrderStatus.delivered
        ? ('Pay ${o.creditTerms(formatDate)}', AppColors.textSecondary)
        : late > 0
        ? ('Overdue by $late day${late == 1 ? '' : 's'}', _red)
        : late == 0
        ? ('Due today', _amber)
        : ('Due in ${-late} day${late == -1 ? '' : 's'}', _amber);
    Widget row(String l, String v, {bool bold = false, Color? c}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l,
              style: AppText.sans(13, color: AppColors.textSecondary),
            ),
          ),
          Text(
            v,
            style: AppText.sans(
              bold ? 14.5 : 13.5,
              weight: bold ? FontWeight.w800 : FontWeight.w600,
              color: c ?? AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '#${o.id}',
                    style: AppText.sans(15, weight: FontWeight.w800),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    label,
                    style: AppText.sans(
                      12,
                      weight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${o.itemCount} items · ordered ${formatDate(o.placedOn)}'
              '${o.deliveredAt == null ? '' : ' · delivered ${formatDate(o.deliveredAt!)}'}',
              style: AppText.sans(12.5, color: AppColors.textSecondary),
            ),
            const Divider(height: 20),
            row('Order total', qar(o.netTotal)),
            if (o.refunded > 0) row('Refunded', '-${qar(o.refunded)}'),
            if (o.paid > 0) row('Paid', qar(o.paid)),
            row(
              o.balance == 0 ? 'Balance' : 'Outstanding',
              qar(o.balance),
              bold: true,
              c: o.isOverdue(now) ? _red : null,
            ),
            row(
              'Credit date',
              due == null ? o.creditTerms(formatDate) : formatDate(due),
            ),
            if (o.settlements.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Payments',
                style: AppText.sans(13, weight: FontWeight.w700),
              ),
              for (final x in o.settlements)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    children: [
                      Icon(
                        x.mode == 'Cash'
                            ? LucideIcons.banknote
                            : LucideIcons.landmark,
                        size: 15,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${formatDate(x.at)} · ${x.mode}'
                          '${x.atDelivery ? ' · paid at delivery' : ''}'
                          '${x.lumpSum > 0 ? ' · part of a ${qar(x.lumpSum)} payment' : ''}',
                          style: AppText.sans(12.5),
                        ),
                      ),
                      Text(
                        qar(x.amount),
                        style: AppText.sans(12.5, weight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
            ],
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                onPressed: () => context.go('/my-orders?id=${o.id}'),
                icon: const Icon(LucideIcons.package, size: 16),
                label: const Text('Order details'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
