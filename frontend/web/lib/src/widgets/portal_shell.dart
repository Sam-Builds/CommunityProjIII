import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:shared/shared.dart';
import '../routing/web_router.dart';
import '../state/web_portal_controller.dart';

class PortalShell extends StatelessWidget {
  const PortalShell({
    super.key,
    required this.controller,
    this.localeController,
    required this.currentRoute,
    required this.breadcrumb,
    required this.onNavigate,
    required this.onGlobalSearch,
    required this.child,
  });

  final WebPortalController controller;
  final LocaleController? localeController;
  final String currentRoute;
  final String breadcrumb;
  final ValueChanged<String> onNavigate;
  final ValueChanged<String> onGlobalSearch;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final extra = context.shopColors;
    final l10n = context.l10n;
    final role = controller.role;
    final allowed = WebRouter.allowedRoutes(role);
    final displayName = controller.session?.user.displayName ?? l10n.roleAdmin;
    final isDark = controller.themeMode == ThemeMode.dark;

    final primaryNav = <_NavItem>[
      if (allowed.contains(AppRoutes.dashboard))
        _NavItem(AppRoutes.dashboard, l10n.navDashboard, Symbols.dashboard),
      if (allowed.contains(AppRoutes.products))
        _NavItem(AppRoutes.products, l10n.navProducts, Symbols.inventory_2),
      if (allowed.contains(AppRoutes.categories))
        _NavItem(AppRoutes.categories, l10n.navCategories, Symbols.category),
      if (allowed.contains(AppRoutes.inventory))
        _NavItem(AppRoutes.inventory, l10n.navInventory, Symbols.warehouse),
      if (allowed.contains(AppRoutes.sales))
        _NavItem(AppRoutes.sales, l10n.navSales, Symbols.receipt_long),
      if (allowed.contains(AppRoutes.reports))
        _NavItem(AppRoutes.reports, l10n.navReports, Symbols.bar_chart),
      if (allowed.contains(AppRoutes.users))
        _NavItem(AppRoutes.users, l10n.navUsers, Symbols.group),
      if (allowed.contains(AppRoutes.auditLog))
        _NavItem(AppRoutes.auditLog, l10n.navAuditLog, Symbols.history),
    ];

    return Scaffold(
      body: Row(
        children: [
          Container(
            width: 240,
            color: extra.sidebar,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Shop POS',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: extra.onSidebar,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        controller.settings.shopName,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: extra.onSidebar.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: ListView(
                    children: [
                      for (final item in primaryNav)
                        _SidebarTile(
                          item: item,
                          selected: currentRoute == item.route,
                          onTap: () => onNavigate(item.route),
                        ),
                    ],
                  ),
                ),
                if (allowed.contains(AppRoutes.settings))
                  _SidebarTile(
                    item: _NavItem(
                      AppRoutes.settings,
                      l10n.navSettings,
                      Symbols.settings,
                    ),
                    selected: currentRoute == AppRoutes.settings,
                    onTap: () => onNavigate(AppRoutes.settings),
                  ),
                const SizedBox(height: 4),
                _SidebarTile(
                  item: _NavItem('logout', l10n.commonSignOut, Symbols.logout),
                  selected: false,
                  onTap: controller.logout,
                ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              children: [
                Container(
                  height: 72,
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  decoration: BoxDecoration(
                    color: scheme.surface,
                    border: Border(bottom: BorderSide(color: scheme.outline)),
                  ),
                  child: Row(
                    children: [
                      Text(
                        breadcrumb,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const Spacer(),
                      SizedBox(
                        width: 280,
                        child: TextField(
                          decoration: InputDecoration(
                            hintText: l10n.webGlobalSearchHint,
                            prefixIcon: const Icon(Symbols.search, size: 20),
                          ),
                          onSubmitted: onGlobalSearch,
                        ),
                      ),
                      if (localeController != null) ...[
                        const SizedBox(width: 10),
                        LanguageSwitchButton(
                          controller: localeController!,
                          compact: true,
                        ),
                      ],
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: controller.toggleThemeMode,
                        tooltip: isDark
                            ? l10n.tooltipLightMode
                            : l10n.tooltipDarkMode,
                        icon: Icon(
                          isDark ? Symbols.light_mode : Symbols.dark_mode,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 8),
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: scheme.primaryContainer,
                        child: Text(
                          displayName.isNotEmpty
                              ? displayName[0].toUpperCase()
                              : 'U',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(displayName, style: theme.textTheme.labelLarge),
                    ],
                  ),
                ),
                Expanded(child: child),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem {
  const _NavItem(this.route, this.label, this.icon);
  final String route;
  final String label;
  final IconData icon;
}

class _SidebarTile extends StatelessWidget {
  const _SidebarTile({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final extra = context.shopColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: selected ? extra.sidebarActive : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Icon(item.icon, size: 20, color: extra.onSidebar),
                const SizedBox(width: 12),
                Text(
                  item.label,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: extra.onSidebar,
                        fontWeight:
                            selected ? FontWeight.w500 : FontWeight.w400,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
