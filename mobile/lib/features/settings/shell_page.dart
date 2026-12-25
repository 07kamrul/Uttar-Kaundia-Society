import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/session.dart';
import '../../../core/di/injector.dart';
import '../../../core/enums/enums.dart';
import '../../../core/feature_flags/feature_flag.dart';
import '../../../core/feature_flags/feature_flags_service.dart';
import '../../../core/layout/responsive.dart';
import '../../../core/navigation/nav_items.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../shared/widgets/net_status_banner.dart';
import '../auth/sign_out.dart';
import '../member/pages/id_card_page.dart' show openIdCard;
import 'help_fab.dart';
import 'settings_bloc.dart';

/// Adaptive navigation shell, items filtered by the resolved permission set:
/// - compact: member → bottom bar (+ "More" sheet), management → drawer
/// - medium: navigation rail
/// - expanded: permanent side panel
class ShellPage extends StatelessWidget {
  const ShellPage({super.key, required this.child});

  /// Bottom bar shows this many routes; the rest live behind "More".
  static const _bottomBarRoutes = 4;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final session = sl<SessionManager>().session;
    if (session == null) {
      // Redirect guard should have caught this; defensive fallback.
      return const Scaffold(body: SizedBox.shrink());
    }
    final flags = sl.isRegistered<FeatureFlagsService>() ? sl<FeatureFlagsService>() : null;
    if (flags == null) return _scaffold(context, session, null);
    // Flags arrive after startup: rebuild the navigation when they do.
    return ListenableBuilder(
        listenable: flags, builder: (ctx, _) => _scaffold(ctx, session, flags));
  }

  Widget _scaffold(BuildContext context, Session session, FeatureFlagsService? flags) {
    bool on(FeatureFlag f) => flags?.isEnabled(f) ?? false;
    final member = session.landingTier == LandingTier.member;
    final visible = AppNav.visibleFor(
      landingTier: session.landingTier,
      can: session.can,
      mergedPayments: on(FeatureFlag.payMergedPage),
      adminConsole: on(FeatureFlag.adminConsole),
    );
    // Batch 3: members navigate by five areas instead of the long menu.
    final areas = member && flags != null && on(FeatureFlag.navFiveAreas);
    // Batch 5: management menu in groups (nav_advanced_section).
    final groups = !member && on(FeatureFlag.navAdvancedSection)
        ? AppNav.adminGroups(
            landingTier: session.landingTier,
            can: session.can,
            adminConsole: on(FeatureFlag.adminConsole),
          )
        : const <NavGroup>[];
    final loc = AppLocalizations.of(context);
    final headers = <int, String>{};
    final grouped = <NavItem>[];
    if (groups.isNotEmpty) {
      grouped.addAll(visible.where((i) => i.route == '/dashboard'));
      for (final g in groups) {
        headers[grouped.length] = g.labelKey(loc);
        grouped.addAll(g.items);
      }
    }
    final navItems = areas
        ? AppNav.memberAreas(flags, can: session.can)
        : groups.isNotEmpty
            ? grouped
            : visible;
    final currentRoute = GoRouterState.of(context).uri.path;
    final selected = areas
        ? _areaIndex(navItems, currentRoute)
        : _selectedIndex(groups.isNotEmpty ? navItems : visible, currentRoute);
    final help = member && on(FeatureFlag.navMergedEntries) ? const HelpFab() : null;
    // net_status_banner: offline / slow strip above the page.
    final page = on(FeatureFlag.netStatusBanner)
        ? Column(children: [const NetStatusBanner(), Expanded(child: child)])
        : child;

    return switch (context.windowSize) {
      WindowSize.expanded => Scaffold(
          appBar: _AppBar(visible: visible, showMenu: false, areas: areas),
          floatingActionButton: help,
          body: Row(
            children: [
              SizedBox(
                width: 280,
                child: _NavPanel(visible: navItems, selected: selected, headers: headers),
              ),
              const VerticalDivider(width: 1),
              Expanded(child: page),
            ],
          ),
        ),
      WindowSize.medium => Scaffold(
          appBar: _AppBar(visible: visible, showMenu: false, areas: areas),
          floatingActionButton: help,
          body: Row(
            children: [
              _Rail(visible: navItems, selected: selected),
              const VerticalDivider(width: 1),
              Expanded(child: page),
            ],
          ),
        ),
      WindowSize.compact => Scaffold(
          appBar: _AppBar(visible: visible, showMenu: !member, areas: areas),
          floatingActionButton: help,
          drawer: member
              ? null
              : Drawer(
                  child: _NavPanel(
                      visible: navItems, selected: selected, popFirst: true, headers: headers)),
          bottomNavigationBar: member && navItems.isNotEmpty
              ? _BottomBar(visible: navItems, selected: selected, areas: areas)
              : null,
          body: page,
        ),
    };
  }

  /// Sub-pages highlight their parent area (route data.area equivalent).
  static int _areaIndex(List<NavItem> areas, String currentRoute) {
    final area = AppNav.areaForRoute(currentRoute);
    return areas.indexWhere((a) => a.area == area);
  }

  static int _selectedIndex(List<NavItem> visible, String currentRoute) {
    return visible.indexWhere(
      (item) => currentRoute == item.route || currentRoute.startsWith('${item.route}/'),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.visible, required this.selected, this.areas = false});

  final List<NavItem> visible;
  final int selected;

  /// Five-area mode: all targets are always shown, no "More" tab.
  final bool areas;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final hasMore = !areas && visible.length > ShellPage._bottomBarRoutes + 1;
    final primary = hasMore ? visible.take(ShellPage._bottomBarRoutes).toList() : visible;
    final overflow = hasMore ? visible.skip(ShellPage._bottomBarRoutes).toList() : <NavItem>[];
    // Routes behind "More" highlight the More tab.
    final index = selected < 0
        ? 0
        : selected < primary.length
            ? selected
            : primary.length;

    return NavigationBar(
      selectedIndex: index,
      onDestinationSelected: (i) {
        if (i < primary.length) {
          context.go(primary[i].route);
        } else {
          _showMore(context, overflow);
        }
      },
      destinations: [
        for (final item in primary)
          NavigationDestination(
            icon: Icon(item.icon),
            selectedIcon: Icon(item.icon, fill: 1),
            label: item.labelKey(loc),
            tooltip: item.labelKey(loc),
          ),
        if (hasMore)
          NavigationDestination(
            icon: const Icon(Icons.apps_outlined),
            selectedIcon: const Icon(Icons.apps),
            label: MaterialLocalizations.of(context).moreButtonTooltip,
          ),
      ],
    );
  }

  void _showMore(BuildContext context, List<NavItem> items) {
    final loc = AppLocalizations.of(context);
    final currentRoute = GoRouterState.of(context).uri.path;
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (sheetContext) => GridView.count(
        shrinkWrap: true,
        crossAxisCount: 3,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 1.05,
        children: [
          for (final item in items)
            _MoreTile(
              item: item,
              label: item.labelKey(loc),
              selected: currentRoute == item.route || currentRoute.startsWith('${item.route}/'),
              onTap: () {
                Navigator.of(sheetContext).pop();
                context.go(item.route);
              },
            ),
        ],
      ),
    );
  }
}

class _MoreTile extends StatelessWidget {
  const _MoreTile({
    required this.item,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final NavItem item;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: selected ? scheme.primaryContainer : scheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(item.icon, color: scheme.primary, size: 28),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Rail extends StatelessWidget {
  const _Rail({required this.visible, required this.selected});

  final List<NavItem> visible;
  final int selected;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    // Many management routes: let the rail scroll instead of overflowing.
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: IntrinsicHeight(
            child: NavigationRail(
              selectedIndex: selected < 0 ? null : selected,
              labelType: NavigationRailLabelType.all,
              groupAlignment: -1,
              onDestinationSelected: (i) => context.go(visible[i].route),
              destinations: [
                for (final item in visible)
                  NavigationRailDestination(
                    icon: Icon(item.icon),
                    selectedIcon: Icon(item.icon, fill: 1),
                    label: SizedBox(
                      width: 72,
                      child: Text(
                        item.labelKey(loc),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
              ],
              trailing: IconButton(
                tooltip: loc.commonLogout,
                icon: const Icon(Icons.logout),
                onPressed: () => signOut(context),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Branded list of destinations — used as the modal drawer on phones and the
/// permanent side panel on large screens.
class _NavPanel extends StatelessWidget {
  const _NavPanel({
    required this.visible,
    required this.selected,
    this.popFirst = false,
    this.headers = const {},
  });

  final List<NavItem> visible;
  final int selected;
  final bool popFirst;

  /// Group headings by the index of the item they precede (nav_advanced_section).
  final Map<int, String> headers;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final theme = Theme.of(context);
    void go(String route) {
      if (popFirst) Navigator.of(context).pop();
      context.go(route);
    }

    return SafeArea(
      child: Column(
        children: [
          if (popFirst)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: const [AppColors.emerald700, AppColors.emerald900],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: theme.colorScheme.secondary,
                    child: Icon(Icons.diversity_3, color: theme.colorScheme.onSecondary),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    loc.brandOrgName,
                    style: theme.textTheme.titleMedium?.copyWith(color: Colors.white),
                  ),
                ],
              ),
            ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                for (var i = 0; i < visible.length; i++) ...[
                  if (headers[i] != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                      child: Text(
                        headers[i]!,
                        style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: ListTile(
                      dense: true,
                      leading: Icon(visible[i].icon),
                      title: Text(
                        visible[i].labelKey(loc),
                        style: TextStyle(
                          fontWeight: i == selected ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                      subtitle: visible[i].descriptionKey == null ? null : Text(visible[i].descriptionKey!(loc)),
                      selected: i == selected,
                      onTap: () => go(visible[i].route),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(12),
            child: ListTile(
              dense: true,
              leading: Icon(Icons.logout, color: theme.colorScheme.error),
              title: Text(loc.commonLogout, style: TextStyle(color: theme.colorScheme.error)),
              onTap: () {
                if (popFirst) Navigator.of(context).pop();
                signOut(context);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AppBar extends StatelessWidget implements PreferredSizeWidget {
  const _AppBar({required this.visible, required this.showMenu, this.areas = false});

  final List<NavItem> visible;
  final bool showMenu;

  /// nav_five_areas: "বাংলা | English" switch in place of the language icon,
  /// theme toggle moved to the profile page.
  final bool areas;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final themeMode = context.select<SettingsBloc, String>((b) => b.state.themeMode);
    return AppBar(
      automaticallyImplyLeading: showMenu,
      title: Row(
        children: [
          ClipOval(
            child: Image.asset('assets/images/logo.jpeg', width: 32, height: 32),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(loc.brandOrgName, overflow: TextOverflow.ellipsis)),
        ],
      ),
      actions: [
        if (areas)
          const _LanguageSwitch()
        else ...[
          // Language toggle beside the theme toggle, mirroring the web app bar.
          IconButton(
            tooltip: loc.commonLanguage,
            icon: const Icon(Icons.translate),
            onPressed: () {
              final bloc = context.read<SettingsBloc>();
              bloc.add(SettingsLanguageChanged(bloc.state.languageCode == 'bn' ? 'en' : 'bn'));
            },
          ),
          IconButton(
            tooltip: loc.commonTheme,
            icon: Icon(switch (themeMode) {
              'dark' => Icons.dark_mode_outlined,
              'light' => Icons.light_mode_outlined,
              _ => Icons.brightness_auto_outlined,
            }),
            onPressed: () {
              final bloc = context.read<SettingsBloc>();
              final next = switch (bloc.state.themeMode) {
                'dark' => 'light',
                'light' => 'system',
                _ => 'dark',
              };
              bloc.add(SettingsThemeChanged(next));
            },
          ),
        ],
        if (visible.any((i) => i.route == '/profile'))
          PopupMenuButton<String>(
            tooltip: loc.navProfile,
            icon: const Icon(Icons.account_circle_outlined),
            onSelected: (value) {
              if (value == 'logout') signOut(context);
              if (value == 'idCard') openIdCard(context);
              if (value == 'password') context.go('/change-password');
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'idCard',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.badge_outlined),
                  title: Text(loc.idCardButton),
                ),
              ),
              PopupMenuItem(
                value: 'password',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.lock_reset),
                  title: Text(loc.memberChangePasswordTitle),
                ),
              ),
              PopupMenuItem(
                value: 'logout',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.logout),
                  title: Text(loc.commonLogout),
                ),
              ),
            ],
          ),
        const SizedBox(width: 4),
      ],
    );
  }
}

/// "বাংলা | English" segmented switch (nav_five_areas).
class _LanguageSwitch extends StatelessWidget {
  const _LanguageSwitch();

  @override
  Widget build(BuildContext context) {
    final code = context.select<SettingsBloc, String>((b) => b.state.languageCode);
    return SegmentedButton<String>(
      key: const Key('languageSwitch'),
      showSelectedIcon: false,
      style: const ButtonStyle(
        visualDensity: VisualDensity.compact,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      segments: const [
        ButtonSegment(value: 'bn', label: Text('বাংলা')),
        ButtonSegment(value: 'en', label: Text('English')),
      ],
      selected: {code == 'en' ? 'en' : 'bn'},
      onSelectionChanged: (s) => context.read<SettingsBloc>().add(SettingsLanguageChanged(s.first)),
    );
  }
}
