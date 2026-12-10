import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../data/legal_content.dart';
import '../services/store_settings.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

enum LegalPage { privacy, terms }

/// Privacy Policy or Terms & Conditions, as a readable single column.
class LegalScreen extends StatelessWidget {
  final LegalPage page;
  const LegalScreen({super.key, required this.page});

  @override
  Widget build(BuildContext context) {
    // Terms quote live delivery charges; rebuild when they change.
    context.watch<StoreSettings>();
    final doc = page == LegalPage.privacy
        ? privacyPolicy()
        : termsAndConditions();
    final mobile = Breakpoints.isMobile(context);

    return PageScroll(
      children: [
        Container(
          color: const Color(0xFFF3EFE7),
          padding: EdgeInsets.symmetric(vertical: mobile ? 32 : 56),
          child: ContentWidth(
            maxWidth: 860,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('LEGAL', style: AppText.eyebrow()),
                const SizedBox(height: 10),
                Text(doc.title, style: AppText.serif(mobile ? 32 : 44)),
                const SizedBox(height: 10),
                Text(
                  'Last updated: $legalLastUpdated',
                  style: AppText.sans(13.5, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 32),
        ContentWidth(
          maxWidth: 860,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(doc.intro, style: _body),
              const SizedBox(height: 8),
              for (final (i, s) in doc.sections.indexed) ...[
                const SizedBox(height: 28),
                Text(
                  '${i + 1}. ${s.heading}',
                  style: AppText.serif(mobile ? 21 : 24),
                ),
                const SizedBox(height: 10),
                for (final b in s.blocks)
                  if (b is String)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(b, style: _body),
                    )
                  else if (b is List<String>)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [for (final item in b) _bullet(item)],
                      ),
                    ),
              ],
              const SizedBox(height: 28),
              const Divider(),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'See also:',
                    style: AppText.sans(14, color: AppColors.textSecondary),
                  ),
                  TextButton(
                    onPressed: () => context.go(
                      page == LegalPage.privacy ? '/terms' : '/privacy',
                    ),
                    child: Text(
                      page == LegalPage.privacy
                          ? 'Terms & Conditions'
                          : 'Privacy Policy',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 48),
            ],
          ),
        ),
      ],
    );
  }

  static final _body = AppText.sans(
    15,
    color: AppColors.textSecondary,
    height: 1.7,
  );

  Widget _bullet(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 9, right: 12, left: 4),
          child: Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: AppColors.accent,
              shape: BoxShape.circle,
            ),
          ),
        ),
        Expanded(child: Text(text, style: _body)),
      ],
    ),
  );
}
