import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_theme.dart';
import '../widgets/common.dart';

class NotFoundScreen extends StatelessWidget {
  final String message;
  const NotFoundScreen({
    super.key,
    this.message = 'This page wandered off to the farm.',
  });

  @override
  Widget build(BuildContext context) {
    return PageScroll(
      children: [
        const SizedBox(height: 100),
        ContentWidth(
          maxWidth: 560,
          child: Column(
            children: [
              const Icon(
                LucideIcons.sprout,
                size: 64,
                color: AppColors.primary,
              ),
              const SizedBox(height: 16),
              Text('Page not found', style: AppText.serif(34)),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppText.sans(15, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.go('/'),
                child: const Text('Back to Home'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 120),
      ],
    );
  }
}
