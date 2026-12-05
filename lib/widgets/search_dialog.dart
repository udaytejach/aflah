import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../data/mock_data.dart';
import '../providers/shop_provider.dart';
import '../theme/app_theme.dart';
import 'common.dart';

Future<void> showSearchDialog(BuildContext context) {
  return showDialog(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.35),
    builder: (_) => const _SearchDialog(),
  );
}

class _SearchDialog extends StatefulWidget {
  const _SearchDialog();

  @override
  State<_SearchDialog> createState() => _SearchDialogState();
}

class _SearchDialogState extends State<_SearchDialog> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _go(String location) {
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    router.go(location);
  }

  @override
  Widget build(BuildContext context) {
    final results = context.read<ShopProvider>().search(_ctrl.text);
    final mobile = Breakpoints.isMobile(context);
    const suggestions = [
      'Ghee',
      'Coconut oil',
      'Millet',
      'Honey',
      'Turmeric',
      'Coffee',
    ];
    return Dialog(
      alignment: Alignment.topCenter,
      insetPadding: EdgeInsets.fromLTRB(16, mobile ? 24 : 80, 16, 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640, maxHeight: 560),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _ctrl,
                autofocus: true,
                onChanged: (_) => setState(() {}),
                onSubmitted: (q) {
                  if (q.trim().isNotEmpty) {
                    _go('/shop?q=${Uri.encodeQueryComponent(q.trim())}');
                  }
                },
                decoration: InputDecoration(
                  hintText: 'Search oils, rice, ghee, spices…',
                  prefixIcon: const Icon(LucideIcons.search),
                  suffixIcon: IconButton(
                    icon: const Icon(LucideIcons.x),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (_ctrl.text.trim().isEmpty) ...[
                Text('POPULAR SEARCHES', style: AppText.eyebrow()),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final s in suggestions)
                      ActionChip(
                        label: Text(s),
                        onPressed: () => setState(() {
                          _ctrl.text = s;
                          _ctrl.selection = TextSelection.collapsed(
                            offset: s.length,
                          );
                        }),
                      ),
                  ],
                ),
              ] else if (results.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    'No products match "${_ctrl.text}".',
                    style: AppText.sans(14, color: AppColors.textSecondary),
                  ),
                )
              else ...[
                Text(
                  '${results.length} result${results.length == 1 ? '' : 's'}',
                  style: AppText.sans(13, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 8),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: results.length,
                    separatorBuilder: (_, _) => const Divider(),
                    itemBuilder: (context, i) {
                      final p = results[i];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        onTap: () => _go('/product/${p.id}'),
                        leading: NetImage(
                          p.images.first,
                          width: 52,
                          height: 52,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        title: Text(
                          p.name,
                          style: AppText.sans(14, weight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '${categoryById(p.categoryId)?.shortName ?? ''} • from ${qar(p.basePrice)}',
                          style: AppText.sans(
                            12.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        trailing: p.isOutOfStock
                            ? const TagBadge('Out of Stock')
                            : const Icon(LucideIcons.arrowRight, size: 16),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () => _go(
                    '/shop?q=${Uri.encodeQueryComponent(_ctrl.text.trim())}',
                  ),
                  icon: const Icon(LucideIcons.arrowRight, size: 16),
                  label: const Text('See all results in Shop'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
