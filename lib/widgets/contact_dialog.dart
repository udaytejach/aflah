import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/mock_data.dart';
import '../theme/app_theme.dart';
import 'common.dart';

Future<void> showContactDialog(BuildContext context) => showDialog(
  context: context,
  builder: (ctx) => Dialog(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const AflahLogo(height: 56),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  icon: const Icon(LucideIcons.x),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text('Contact Us', style: AppText.serif(26)),
            const SizedBox(height: 4),
            Text(
              ContactInfo.company,
              style: AppText.sans(14, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 20),
            _row(LucideIcons.mail, 'Email', ContactInfo.email),
            _row(LucideIcons.phone, 'Contact No.', ContactInfo.phone),
            _row(LucideIcons.smartphone, 'Mobile', ContactInfo.mobile),
          ],
        ),
      ),
    ),
  ),
);

Widget _row(IconData icon, String label, String value) => Padding(
  padding: const EdgeInsets.only(bottom: 14),
  child: Row(
    children: [
      CircleAvatar(
        radius: 18,
        backgroundColor: AppColors.primarySoft,
        child: Icon(icon, size: 17, color: AppColors.primary),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppText.sans(12, color: AppColors.textSecondary),
            ),
            SelectableText(
              value,
              style: AppText.sans(15, weight: FontWeight.w700),
            ),
          ],
        ),
      ),
    ],
  ),
);
