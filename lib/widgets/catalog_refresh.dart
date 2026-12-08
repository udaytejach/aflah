import 'package:flutter/widgets.dart';

import '../services/catalog_service.dart';
import '../services/store_settings.dart';

/// Rebuilds everything below it when the catalog or the delivery charges
/// change (an admin edit),
/// keeping page state such as forms and scroll position. Screens read the
/// catalog through plain functions, so they can't subscribe one by one.
class CatalogRefresh extends StatefulWidget {
  const CatalogRefresh({super.key, required this.child});
  final Widget child;

  @override
  State<CatalogRefresh> createState() => _CatalogRefreshState();
}

class _CatalogRefreshState extends State<CatalogRefresh> {
  @override
  void initState() {
    super.initState();
    Catalog.instance.addListener(_refresh);
    StoreSettings.instance.addListener(_refresh);
  }

  void _refresh() {
    if (!mounted) return;
    void mark(Element e) {
      e.markNeedsBuild();
      e.visitChildren(mark);
    }

    (context as Element).visitChildren(mark);
  }

  @override
  void dispose() {
    Catalog.instance.removeListener(_refresh);
    StoreSettings.instance.removeListener(_refresh);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
