import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/layout/responsive.dart';
import '../../core/navigation/nav_items.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/widgets.dart';
import 'hub_tile_texts.dart';

/// Grid of large tiles, two per row on phones.
class HubTileGrid extends StatelessWidget {
  const HubTileGrid({super.key, required this.items});

  final List<NavItem> items;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.pageGutter, vertical: 8),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 720 ? 3 : 2;
          final width = (constraints.maxWidth - 12 * (columns - 1)) / columns;
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [for (final t in items) SizedBox(width: width, child: _HubTile(item: t))],
          );
        },
      ),
    );
  }
}

class _HubTile extends StatelessWidget {
  const _HubTile({required this.item});

  final NavItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context);
    final description = hubTileDescription(loc, item.route);
    return Material(
      color: theme.colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        key: Key('hubTile_${item.route}'),
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: () => context.go(item.route),
        child: Container(
          constraints: const BoxConstraints(minHeight: 112),
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(item.icon, size: 36, color: theme.colorScheme.primary),
              const SizedBox(height: 8),
              Text(hubTileLabel(loc, item), textAlign: TextAlign.center, style: theme.textTheme.titleSmall),
              if (description != null) ...[
                const SizedBox(height: 4),
                Text(
                  description,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact rows for the rarely used entries ("আরও").
class HubRowList extends StatelessWidget {
  const HubRowList({super.key, required this.items});

  final List<NavItem> items;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final item in items)
            ListTile(
              key: Key('hubTile_${item.route}'),
              leading: Icon(item.icon, color: Theme.of(context).colorScheme.primary),
              title: Text(hubTileLabel(loc, item)),
              subtitle: switch (hubTileDescription(loc, item.route)) {
                final String text => Text(text),
                null => null,
              },
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go(item.route),
            ),
        ],
      ),
    );
  }
}
