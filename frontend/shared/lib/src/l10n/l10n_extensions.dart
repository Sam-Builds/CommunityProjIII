import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../api/api_exception.dart';
import '../models/enums.dart';
import 'generated/app_localizations.dart';

extension ShopPosL10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}

extension StockStatusL10n on StockStatus {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
        StockStatus.inStock => l10n.statusInStock,
        StockStatus.lowStock => l10n.statusLowStock,
        StockStatus.outOfStock => l10n.statusOutOfStock,
      };
}

extension PaymentMethodL10n on PaymentMethod {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
        PaymentMethod.cash => l10n.paymentCash,
        PaymentMethod.card => l10n.paymentCard,
        PaymentMethod.upi => l10n.paymentUpi,
        PaymentMethod.other => l10n.paymentOther,
      };
}

extension SaleStatusL10n on SaleStatus {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
        SaleStatus.completed => l10n.saleStatusCompleted,
        SaleStatus.refunded => l10n.saleStatusRefunded,
        SaleStatus.voided => l10n.saleStatusVoided,
      };
}

extension UserRoleL10n on UserRole {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
        UserRole.admin => l10n.roleAdmin,
        UserRole.cashier => l10n.roleCashier,
        UserRole.stockKeeper => l10n.roleStockKeeper,
      };
}

extension StockMovementTypeL10n on StockMovementType {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
        StockMovementType.inMovement => l10n.movementIn,
        StockMovementType.outMovement => l10n.movementOut,
        StockMovementType.adjust => l10n.movementAdjust,
      };
}

extension StockMovementReasonL10n on StockMovementReason {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
        StockMovementReason.openingStock => l10n.reasonOpeningStock,
        StockMovementReason.stockIn => l10n.reasonStockIn,
        StockMovementReason.sale => l10n.reasonSale,
        StockMovementReason.adjustment => l10n.reasonAdjustment,
        StockMovementReason.voidReturn => l10n.reasonVoidReturn,
        StockMovementReason.refundReturn => l10n.reasonRefundReturn,
      };
}

abstract final class DateTimeLocalizer {
  static String formatDate(DateTime dateTime, Locale locale) {
    return DateFormat.yMMMd(locale.languageCode).format(dateTime.toLocal());
  }

  static String formatDateTime(DateTime dateTime, Locale locale) {
    return DateFormat.yMMMd(locale.languageCode)
        .add_jm()
        .format(dateTime.toLocal());
  }

  static String formatTime(DateTime dateTime, Locale locale) {
    return DateFormat.jm(locale.languageCode).format(dateTime.toLocal());
  }

  static String formatWeekdayShort(int weekday, Locale locale) {
    return DateFormat.E(locale.languageCode).format(
      DateTime(2024, 1, weekday.clamp(1, 7)),
    );
  }

  static String formatRelative(
    DateTime dateTime,
    AppLocalizations l10n,
    Locale locale, {
    DateTime? now,
  }) {
    final current = (now ?? DateTime.now()).toLocal();
    final target = dateTime.toLocal();
    final diff = current.difference(target);
    if (diff.inMinutes < 1) return l10n.timeJustNow;
    if (diff.inMinutes < 60) return l10n.timeMinutesAgo(diff.inMinutes);
    if (diff.inHours < 24 && current.day == target.day) {
      return l10n.timeHoursAgo(diff.inHours);
    }
    final yesterday = current.subtract(const Duration(days: 1));
    if (target.year == yesterday.year &&
        target.month == yesterday.month &&
        target.day == yesterday.day) {
      return l10n.commonYesterday;
    }
    return formatDate(target, locale);
  }
}

abstract final class ApiErrorLocalizer {
  static String localize(AppLocalizations l10n, Object error) {
    if (error is! ApiException) {
      return l10n.errUnknown;
    }

    switch (error.code) {
      case 'NETWORK_ERROR':
        return l10n.errNetwork;
      case 'AUTH_INVALID_CREDENTIALS':
        return l10n.errInvalidCredentials;
      case 'AUTH_RATE_LIMITED':
        return l10n.errRateLimited;
      case 'AUTH_USERNAME_REQUIRED':
      case 'AUTH_SECRET_REQUIRED':
        return l10n.authEnterCredentialsError;
      case 'STOCK_INSUFFICIENT':
      case 'SALE_INSUFFICIENT_STOCK':
        return l10n.errStockInsufficient;
      case 'STOCK_NEGATIVE_QUANTITY':
        return l10n.errStockNegativeQuantity;
      case 'STOCK_ZERO_QUANTITY':
        return l10n.errStockZeroQuantity;
      case 'SALE_UNDERPAYMENT':
        return l10n.errSaleUnderpayment;
      case 'SALE_LINES_REQUIRED':
        return l10n.errSaleLinesRequired;
      case 'SALE_PRODUCT_INACTIVE':
        return l10n.errSaleProductInactive;
      case 'SALE_VOID_REASON_REQUIRED':
        return l10n.errSaleVoidReasonRequired;
      case 'SALE_ALREADY_VOIDED':
        return l10n.errSaleAlreadyVoided;
      case 'PRODUCT_DUPLICATE_SKU':
        return l10n.errDuplicateSku;
      case 'PRODUCT_DUPLICATE_BARCODE':
        return l10n.errDuplicateBarcode;
      case 'PRODUCT_NOT_FOUND':
        return l10n.errProductNotFound;
      case 'PRODUCT_NAME_SKU_REQUIRED':
        return l10n.errProductRequiredFields;
      case 'PRODUCT_NEGATIVE_VALUES':
        return l10n.errProductNegativeValues;
      case 'CATEGORY_NOT_FOUND':
        return l10n.errCategoryNotFound;
      case 'CATEGORY_DUPLICATE':
        return l10n.errCategoryDuplicate;
      case 'CATEGORY_NAME_REQUIRED':
        return l10n.errCategoryNameRequired;
      case 'CATEGORY_NOT_EMPTY':
        return l10n.errCategoryNotEmpty;
      case 'USER_DUPLICATE_USERNAME':
        return l10n.errDuplicateUsername;
      case 'USER_CANNOT_DEACTIVATE_SELF':
        return l10n.errCannotDeactivateSelf;
      case 'USER_FIELDS_REQUIRED':
        return l10n.errUserFieldsRequired;
      case 'SETTINGS_REQUIRED_FIELDS':
        return l10n.errSettingsRequired;
      case 'SETTINGS_INVALID_VALUES':
        return l10n.errSettingsInvalid;
      case 'KIOSK_STOCK_KEEPER_FORBIDDEN':
        return l10n.errForbidden;
      case 'SHIFT_NOT_OPEN':
        return l10n.kioskNoShiftBanner;
    }

    if (error.statusCode == 401) return l10n.errUnauthorized;
    if (error.statusCode == 403) return l10n.errForbidden;
    if (error.statusCode == 429) return l10n.errRateLimited;
    if (error.statusCode == null) return l10n.errNetwork;

    return l10n.errUnknown;
  }
}
