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

    return NavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: (i) => onNavigate(destinations[i]),
      destinations: const [
        NavigationDestination(
          icon: Icon(Symbols.home, size: 24),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Icon(Symbols.barcode_scanner, size: 24),
          label: 'Scan',
        ),
        NavigationDestination(
          icon: Icon(Symbols.search, size: 24),
          label: 'Search',
        ),
        NavigationDestination(
          icon: Icon(Symbols.settings, size: 24),
          label: 'Settings',
        ),
      ],
    );
  }
}
