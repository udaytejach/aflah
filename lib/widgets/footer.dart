import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/mock_data.dart';
import '../theme/app_theme.dart';
import 'common.dart';

class AppFooter extends StatelessWidget {
  const AppFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final mobile = Breakpoints.isMobile(context);
    final desktop = Breakpoints.isDesktop(context);

    final brand = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AflahLogo(height: 88, onDark: true),
        const SizedBox(height: 18),
        Text(
          'Certified organic staples, lab-tested batch by batch and traceable to the farm.',
          style: AppText.sans(
            13.5,
            color: Colors.white.withValues(alpha: 0.75),
            height: 1.6,
          ),
        ),
      ],
    );

    final cols = [
      _FooterColumn(
        title: 'Quick Links',
        links: [
          ('Shop All', '/shop'),
          ('My Orders', '/my-orders'),
          ('My Account', '/account'),
        ],
      ),
      _FooterColumn(
        title: 'Categories',
        links: [
          for (final c in categories.take(7)) (c.shortName, '/shop/${c.id}'),
        ],
      ),
      _FooterColumn(
        title: 'Get in touch',
        links: const [],
        extra: [
          _contact(LucideIcons.building2, ContactInfo.company),
          _contact(LucideIcons.mail, ContactInfo.email),
          _contact(LucideIcons.phone, 'Tel: ${ContactInfo.phone}'),
          _contact(LucideIcons.smartphone, 'Mobile: ${ContactInfo.mobile}'),
        ],
      ),
    ];

    return Container(
      color: AppColors.primaryDark,
      padding: EdgeInsets.symmetric(vertical: mobile ? 40 : 64),
      child: ContentWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (desktop)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 4, child: brand),
                  const SizedBox(width: 56),
                  for (final c in cols) Expanded(flex: 2, child: c),
                ],
              )
            else ...[
              brand,
              const SizedBox(height: 36),
              ResponsiveWrap(
                mobile: 1,
                tablet: 3,
                desktop: 3,
                spacing: 24,
                runSpacing: 28,
                children: cols,
              ),
            ],
            const SizedBox(height: 40),
            Divider(color: Colors.white.withValues(alpha: 0.15)),
            const SizedBox(height: 20),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              runSpacing: 12,
              spacing: 24,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  '© 2026 ${ContactInfo.company}. All rights reserved.',
                  style: AppText.sans(
                    12.5,
                    color: Colors.white.withValues(alpha: 0.6),
                  ),
                ),
                Wrap(
                  spacing: 20,
                  children: [
                    for (final (label, route) in const [
                      ('Privacy Policy', '/privacy'),
                      ('Terms & Conditions', '/terms'),
                    ])
                      InkWell(
                        onTap: () => context.go(route),
                        child: Text(
                          label,
                          style: AppText.sans(
                            12.5,
                            weight: FontWeight.w600,
                            color: Colors.white.withValues(alpha: 0.85),
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    '🇶🇦  Qatar • QAR',
                    style: AppText.sans(
                      12.5,
                      weight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static Widget _contact(IconData icon, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColors.goldSoft),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: AppText.sans(
              13.5,
              color: Colors.white.withValues(alpha: 0.8),
            ),
          ),
        ),
      ],
    ),
  );
}

class _FooterColumn extends StatelessWidget {
  final String title;
  final List<(String, String)> links;
  final List<Widget> extra;

  const _FooterColumn({
    required this.title,
    required this.links,
    this.extra = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: AppText.eyebrow(color: AppColors.goldSoft),
        ),
        const SizedBox(height: 16),
        for (final (label, route) in links)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              onTap: () => context.go(route),
              child: Text(
                label,
                style: AppText.sans(
                  14,
                  color: Colors.white.withValues(alpha: 0.85),
                ),
              ),
            ),
          ),
        ...extra,
      ],
    );
  }
}
