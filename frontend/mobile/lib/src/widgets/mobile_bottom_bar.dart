import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:shared/shared.dart';

class MobileBottomBar extends StatelessWidget {
  const MobileBottomBar({
    super.key,
    required this.currentRoute,
    required this.homeRoute,
    required this.onNavigate,
  });

  final String currentRoute;
  final String homeRoute;
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    final destinations = <String>[
      homeRoute,
      AppRoutes.scan,
      AppRoutes.search,
      AppRoutes.settings,
    ];

    int selectedIndex = destinations.indexOf(currentRoute);
    if (selectedIndex < 0) selectedIndex = 0;

    final l10n = context.l10n;
    return NavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: (i) => onNavigate(destinations[i]),
      destinations: [
        NavigationDestination(
          icon: const Icon(Symbols.home, size: 24),
          label: l10n.commonHome,
        ),
        NavigationDestination(
          icon: const Icon(Symbols.barcode_scanner, size: 24),
          label: l10n.commonScan,
        ),
        NavigationDestination(
          icon: const Icon(Symbols.search, size: 24),
          label: l10n.commonSearch,
        ),
        NavigationDestination(
          icon: const Icon(Symbols.settings, size: 24),
          label: l10n.commonSettings,
        ),
      ],
    );
  }
}
