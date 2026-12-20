import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  group('ShopPosTheme', () {
    test('light ColorScheme and ShopPosColors match Figma tokens', () {
      final theme = ShopPosTheme.light();
      final scheme = theme.colorScheme;
      final extra = theme.extension<ShopPosColors>()!;

      expect(scheme.primary, const Color(0xFF1D4ED8));
      expect(scheme.onPrimary, const Color(0xFFFFFFFF));
      expect(scheme.primaryContainer, const Color(0xFFDBE4FF));
      expect(scheme.onPrimaryContainer, const Color(0xFF0A2A8A));
      expect(scheme.surface, const Color(0xFFF6F8FC));
      expect(scheme.surfaceContainer, const Color(0xFFFFFFFF));
      expect(scheme.surfaceContainerHigh, const Color(0xFFEEF2F8));
      expect(scheme.onSurface, const Color(0xFF0F172A));
      expect(scheme.onSurfaceVariant, const Color(0xFF64748B));
      expect(scheme.outline, const Color(0xFFD5DCE8));
      expect(scheme.error, const Color(0xFFB91C1C));
      expect(scheme.errorContainer, const Color(0xFFFEE2E2));

      expect(extra.sidebar, const Color(0xFF0F1B33));
      expect(extra.onSidebar, const Color(0xFFE2E8F0));
      expect(extra.sidebarActive, const Color(0xFF26365A));
      expect(extra.success, const Color(0xFF15803D));
      expect(extra.successContainer, const Color(0xFFDCFCE7));
      expect(extra.warning, const Color(0xFFB45309));
      expect(extra.warningContainer, const Color(0xFFFEF3C7));
    });

    test('dark ColorScheme and ShopPosColors match Figma tokens', () {
      final theme = ShopPosTheme.dark();
      final scheme = theme.colorScheme;
      final extra = theme.extension<ShopPosColors>()!;

      expect(scheme.primary, const Color(0xFF8FB0FF));
      expect(scheme.onPrimary, const Color(0xFF0A1A44));
      expect(scheme.primaryContainer, const Color(0xFF1E3A8A));
      expect(scheme.onPrimaryContainer, const Color(0xFFDBE4FF));
      expect(scheme.surface, const Color(0xFF0B1220));
      expect(scheme.surfaceContainer, const Color(0xFF131C2E));
      expect(scheme.surfaceContainerHigh, const Color(0xFF1B2640));
      expect(scheme.onSurface, const Color(0xFFE6EDF7));
      expect(scheme.onSurfaceVariant, const Color(0xFF9AA7BD));
      expect(scheme.outline, const Color(0xFF2A3850));
      expect(scheme.error, const Color(0xFFF87171));
      expect(scheme.errorContainer, const Color(0xFF7F1D1D));

      expect(extra.sidebar, const Color(0xFF070D18));
      expect(extra.onSidebar, const Color(0xFFCBD5E1));
      expect(extra.sidebarActive, const Color(0xFF1B2640));
      expect(extra.success, const Color(0xFF4ADE80));
      expect(extra.successContainer, const Color(0xFF14532D));
      expect(extra.warning, const Color(0xFFFBBF24));
      expect(extra.warningContainer, const Color(0xFF78350F));
    });
  });
}
