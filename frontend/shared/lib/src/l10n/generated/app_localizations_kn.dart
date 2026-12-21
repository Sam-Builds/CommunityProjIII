// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kannada (`kn`).
class AppLocalizationsKn extends AppLocalizations {
  AppLocalizationsKn([String locale = 'kn']) : super(locale);

  @override
  String get appTitle => 'ಶಾಪ್ ಪಿಒಎಸ್';

  @override
  String get languageSwitchLabel => 'English / ಕನ್ನಡ';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageKannada => 'ಕನ್ನಡ';

  @override
  String get commonSave => 'ಉಳಿಸಿ';

  @override
  String get commonCancel => 'ರದ್ದುಮಾಡಿ';

  @override
  String get commonConfirm => 'ಖಚಿತಪಡಿಸಿ';

  @override
  String get commonRetry => 'ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ';

  @override
  String get commonRetrying => 'ಪ್ರಯತ್ನಿಸಲಾಗುತ್ತಿದೆ...';

  @override
  String get commonBack => 'ಹಿಂದೆ';

  @override
  String get commonClose => 'ಮುಚ್ಚಿ';

  @override
  String get commonEdit => 'ತಿದ್ದಿ';

  @override
  String get commonDelete => 'ಅಳಿಸಿ';

  @override
  String get commonClear => 'ತೆರವುಗೊಳಿಸಿ';

  @override
  String get commonSignIn => 'ಲಾಗಿನ್ ಆಗಿ';

  @override
  String get commonSigningIn => 'ಲಾಗಿನ್ ಆಗುತ್ತಿದೆ...';

  @override
  String get commonSignOut => 'ಲಾಗ್ ಔಟ್';

  @override
  String get commonSaving => 'ಉಳಿಸಲಾಗುತ್ತಿದೆ...';

  @override
  String get commonExportCsv => 'CSV ರಫ್ತು';

  @override
  String get commonAll => 'ಎಲ್ಲಾ';

  @override
  String get commonSearch => 'ಹುಡುಕಿ';

  @override
  String get commonHome => 'ಮುಖಪುಟ';

  @override
  String get commonScan => 'ಸ್ಕ್ಯಾನ್';

  @override
  String get commonSettings => 'ಸೆಟ್ಟಿಂಗ್‌ಗಳು';

  @override
  String get commonActive => 'ಸಕ್ರಿಯ';

  @override
  String get commonInactive => 'ನಿಷ್ಕ್ರಿಯ';

  @override
  String get commonConnected => 'ಸಂಪರ್ಕಗೊಂಡಿದೆ';

  @override
  String get commonOffline => 'ಆಫ್‌ಲೈನ್';

  @override
  String get commonToday => 'ಇಂದು';

  @override
  String get commonYesterday => 'ನಿನ್ನೆ';

  @override
  String commonDaysCount(int days) {
    return '$days ದಿನಗಳು';
  }

  @override
  String commonItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ವಸ್ತುಗಳು',
      one: '1 ವಸ್ತು',
      zero: '0 ವಸ್ತುಗಳು',
    );
    return '$_temp0';
  }

  @override
  String commonBillCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ಬಿಲ್‌ಗಳು',
      one: '1 ಬಿಲ್',
      zero: '0 ಬಿಲ್‌ಗಳು',
    );
    return '$_temp0';
  }

  @override
  String commonInStockCount(int count) {
    return '$count ಸ್ಟಾಕ್‌ನಲ್ಲಿದೆ';
  }

  @override
  String commonLeftCount(int count) {
    return '$count ಬಾಕಿ ಇದೆ';
  }

  @override
  String commonMinThreshold(int count) {
    return 'ಕನಿಷ್ಠ $count';
  }

  @override
  String get statusInStock => 'ಸ್ಟಾಕ್ ಇದೆ';

  @override
  String get statusLowStock => 'ಕಡಿಮೆ ಸ್ಟಾಕ್';

  @override
  String get statusOutOfStock => 'ಸ್ಟಾಕ್ ಇಲ್ಲ';

  @override
  String get paymentCash => 'ನಗದು';

  @override
  String get paymentCard => 'ಕಾರ್ಡ್';

  @override
  String get paymentUpi => 'ಯುಪಿಐ';

  @override
  String get paymentOther => 'ಇತರೆ';

  @override
  String get saleStatusCompleted => 'ಪೂರ್ಣಗೊಂಡಿದೆ';

  @override
  String get saleStatusRefunded => 'ಮರುಪಾವತಿ';

  @override
  String get saleStatusVoided => 'ರದ್ದುಗೊಂಡಿದೆ';

  @override
  String get roleAdmin => 'ನಿರ್ವಾಹಕ';

  @override
  String get roleCashier => 'ಕ್ಯಾಷಿಯರ್';

  @override
  String get roleStockKeeper => 'ಸ್ಟಾಕ್ ಕೀಪರ್';

  @override
  String get movementIn => 'ಸ್ಟಾಕ್ ಒಳಬಂದಿದೆ';

  @override
  String get movementOut => 'ಸ್ಟಾಕ್ ಹೊರಹೋಗಿದೆ';

  @override
  String get movementAdjust => 'ಹೊಂದಾಣಿಕೆ';

  @override
  String get reasonOpeningStock => 'ಆರಂಭಿಕ ಸ್ಟಾಕ್';

  @override
  String get reasonStockIn => 'ಪೂರೈಕೆದಾರರಿಂದ ಸ್ವೀಕರಿಸಲಾಗಿದೆ';

  @override
  String get reasonSale => 'ಮಾರಾಟ';

  @override
  String get reasonAdjustment => 'ಸ್ಟಾಕ್ ಎಣಿಕೆ ಹೊಂದಾಣಿಕೆ';

  @override
  String get reasonVoidReturn => 'ರದ್ದು ಮರಳಿಕೆ';

  @override
  String get reasonRefundReturn => 'ಗ್ರಾಹಕ ಮರಳಿಕೆ';

  @override
  String get scanFieldHint =>
      'ಬಾರ್‌ಕೋಡ್ ಸ್ಕ್ಯಾನ್ ಮಾಡಿ ಅಥವಾ SKU / ಹೆಸರು ಟೈಪ್ ಮಾಡಿ';

  @override
  String get kioskScanFieldHint => 'ಬಾರ್‌ಕೋಡ್ ಸ್ಕ್ಯಾನ್ ಮಾಡಿ ಅಥವಾ SKU ಟೈಪ್ ಮಾಡಿ';

  @override
  String get tooltipDecreaseQty => 'ಪ್ರಮಾಣ ಕಡಿಮೆ ಮಾಡಿ';

  @override
  String get tooltipIncreaseQty => 'ಪ್ರಮಾಣ ಹೆಚ್ಚಿಸಿ';

  @override
  String get tooltipRemoveItem => 'ವಸ್ತುವನ್ನು ತೆಗೆಯಿರಿ';

  @override
  String get tooltipEditProduct => 'ವಸ್ತು ತಿದ್ದಿ';

  @override
  String get tooltipDeactivateProduct => 'ವಸ್ತು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಿ';

  @override
  String get tooltipLockScreen => 'ಪರದೆ ಲಾಕ್ ಮಾಡಿ';

  @override
  String get tooltipLightMode => 'ಲೈಟ್ ಮೋಡ್‌ಗೆ ಬದಲಿಸಿ';

  @override
  String get tooltipDarkMode => 'ಡಾರ್ಕ್ ಮೋಡ್‌ಗೆ ಬದಲಿಸಿ';

  @override
  String get tooltipLowStockAlerts => 'ಕಡಿಮೆ ಸ್ಟಾಕ್ ಎಚ್ಚರಿಕೆಗಳು';

  @override
  String get authUsername => 'ಬಳಕೆದಾರ ಹೆಸರು';

  @override
  String get authEnterUsername => 'ಬಳಕೆದಾರ ಹೆಸರು ನಮೂದಿಸಿ';

  @override
  String get authPassword => 'ಪಾಸ್‌ವರ್ಡ್';

  @override
  String get authEnterPassword => 'ಪಾಸ್‌ವರ್ಡ್ ನಮೂದಿಸಿ';

  @override
  String get authPin => 'ಪಿನ್';

  @override
  String get authEnterPin => '••••';

  @override
  String get authKeepSignedIn => 'ಈ ಸಾಧನದಲ್ಲಿ ಲಾಗಿನ್ ಆಗಿ ಇರಿ';

  @override
  String get authForgotPassword => 'ಪಾಸ್‌ವರ್ಡ್ ಮರೆತಿದ್ದೀರಾ?';

  @override
  String get authForgotPasswordHint =>
      'ನಿಮ್ಮ ಪಾಸ್‌ವರ್ಡ್ ಮರುಹೊಂದಿಸಲು ಅಂಗಡಿ ನಿರ್ವಾಹಕರನ್ನು ಕೇಳಿ.';

  @override
  String get authEnterCredentialsError =>
      'ಬಳಕೆದಾರ ಹೆಸರು ಮತ್ತು ಪಾಸ್‌ವರ್ಡ್ ನಮೂದಿಸಿ.';

  @override
  String get authEnterPinCredentialsError =>
      'ಬಳಕೆದಾರ ಹೆಸರು ಮತ್ತು ಪಿನ್ ನಮೂದಿಸಿ.';

  @override
  String get authCounterSignIn => 'ಕೌಂಟರ್ ಲಾಗಿನ್';

  @override
  String get authConnectedToServer => 'ಸರ್ವರ್‌ಗೆ ಸಂಪರ್ಕಗೊಂಡಿದೆ';

  @override
  String get authUseDifferentAccount => 'ಬೇರೆ ಖಾತೆ ಬಳಸಿ';

  @override
  String get authSignInWithPin => '4-ಅಂಕಿಯ ಪಿನ್ ಮೂಲಕ ಲಾಗಿನ್ ಆಗಿ';

  @override
  String get authWelcomeBack => 'ಮತ್ತೆ ಸ್ವಾಗತ';

  @override
  String get authMobileSubtitle => 'ಸ್ಟಾಕ್ ಮತ್ತು ಬೆಲೆ ಪರಿಶೀಲಿಸಲು ಲಾಗಿನ್ ಆಗಿ';

  @override
  String get authPortalSubtitle =>
      'ಸಣ್ಣ ಅಂಗಡಿಗಳಿಗಾಗಿ ಸ್ಟಾಕ್, ಬಿಲ್ಲಿಂಗ್ ಮತ್ತು ಮಾರಾಟ';

  @override
  String get authPortalFooter =>
      'ಸ್ಟಾಕ್, ಬೆಲೆಗಳು ಮತ್ತು ಮಾರಾಟ ನಿರ್ವಹಿಸಲು ಲಾಗಿನ್ ಆಗಿ.';

  @override
  String get kioskEnterYourPin => 'ನಿಮ್ಮ ಪಿನ್ ನಮೂದಿಸಿ';

  @override
  String get kioskIncorrectPin => 'ತಪ್ಪು ಪಿನ್. ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String kioskCounterPlatform(String counter, String platform) {
    return '$counter · $platform ಕಿಯೋಸ್ಕ್';
  }

  @override
  String get kioskHeldButton => 'ತಡೆಹಿಡಿದವು';

  @override
  String kioskHeldButtonCount(int count) {
    return 'ತಡೆಹಿಡಿದವು ($count)';
  }

  @override
  String get kioskShiftOpenBadge => 'ಶಿಫ್ಟ್ ತೆರೆದಿದೆ';

  @override
  String get kioskOpenShift => 'ಶಿಫ್ಟ್ ತೆರೆಯಿರಿ';

  @override
  String get kioskCloseShift => 'ಶಿಫ್ಟ್ ಮುಚ್ಚಿ';

  @override
  String get kioskShiftAlreadyOpen => 'ಶಿಫ್ಟ್ ಈಗಾಗಲೇ ತೆರೆದಿದೆ';

  @override
  String get kioskOpenShiftSubtitle =>
      'ಮೊದಲ ಮಾರಾಟಕ್ಕೂ ಮುನ್ನ ಕ್ಯಾಶ್ ಡ್ರಾಯರ್ ಹಣವನ್ನು ಎಣಿಸಿ.';

  @override
  String get kioskStartingCash => 'ಆರಂಭಿಕ ನಗದು';

  @override
  String kioskOpenedBy(String name) {
    return '$name ಅವರಿಂದ ತೆರೆಯಲಾಗಿದೆ';
  }

  @override
  String get kioskNoShiftOpen => 'ಪ್ರಸ್ತುತ ಯಾವುದೇ ಶಿಫ್ಟ್ ತೆರೆದಿಲ್ಲ';

  @override
  String get kioskExpectedCash => 'ನಿರೀಕ್ಷಿತ ನಗದು';

  @override
  String get kioskCountedCash => 'ಎಣಿಸಿದ ನಗದು';

  @override
  String get kioskDifference => 'ವ್ಯತ್ಯಾಸ';

  @override
  String get kioskOfflineBanner =>
      'ಆಫ್‌ಲೈನ್: ಸರ್ವರ್ ಸಂಪರ್ಕವಿಲ್ಲ. ಸಂಪರ್ಕ ಮರುಸ್ಥಾಪನೆಯಾಗುವವರೆಗೆ ಹೊಸ ಮಾರಾಟ ನಿರ್ಬಂಧಿಸಲಾಗಿದೆ.';

  @override
  String get kioskNoShiftBanner =>
      'ಯಾವುದೇ ಶಿಫ್ಟ್ ತೆರೆದಿಲ್ಲ. ಮಾರಾಟ ಪೂರ್ಣಗೊಳಿಸುವ ಮೊದಲು ಶಿಫ್ಟ್ ತೆರೆಯಿರಿ.';

  @override
  String kioskNoProductFound(String code) {
    return '\"$code\" ಗೆ ಯಾವುದೇ ವಸ್ತು ಕಂಡುಬಂದಿಲ್ಲ.';
  }

  @override
  String get kioskInsufficientStockTitle => 'ಸಾಕಷ್ಟು ಸ್ಟಾಕ್ ಇಲ್ಲ';

  @override
  String kioskInsufficientStockMessage(String name, int count) {
    return '$name ಸ್ಟಾಕ್‌ನಲ್ಲಿ ಕೇವಲ $count ಮಾತ್ರ ಇದೆ. ಆದರೂ ಸೇರಿಸಬೇಕೆ?';
  }

  @override
  String get kioskOverride => 'ಆದರೂ ಸೇರಿಸಿ';

  @override
  String get kioskClearSaleTitle => 'ಮಾರಾಟ ತೆರವುಗೊಳಿಸಬೇಕೆ?';

  @override
  String get kioskClearSaleMessage =>
      'ಪ್ರಸ್ತುತ ಕಾರ್ಟ್‌ನಿಂದ ಎಲ್ಲಾ ವಸ್ತುಗಳನ್ನು ತೆಗೆದುಹಾಕಬೇಕೆ?';

  @override
  String get kioskClearSale => 'ತೆರವುಗೊಳಿಸಿ';

  @override
  String get kioskHoldSale => 'ತಡೆಹಿಡಿಯಿರಿ';

  @override
  String get kioskDiscount => 'ರಿಯಾಯಿತಿ';

  @override
  String kioskCartTitle(String items) {
    return 'ಕಾರ್ಟ್ · $items';
  }

  @override
  String get kioskCartEmptyTitle => 'ಕಾರ್ಟ್ ಖಾಲಿಯಾಗಿದೆ';

  @override
  String get kioskCartEmptySubtitle =>
      'ಮೇಲೆ ಬಾರ್‌ಕೋಡ್ ಸ್ಕ್ಯಾನ್ ಮಾಡಿ ಅಥವಾ ಹೆಸರು/SKU ಹುಡುಕಿ.';

  @override
  String get kioskSummary => 'ಸಾರಾಂಶ';

  @override
  String get kioskItemsLabel => 'ವಸ್ತುಗಳು';

  @override
  String get kioskSubtotal => 'ಉಪ-ಮೊತ್ತ';

  @override
  String get kioskTax => 'ತೆರಿಗೆ';

  @override
  String get kioskTotalDue => 'ಪಾವತಿಸಬೇಕಾದ ಮೊತ್ತ';

  @override
  String get kioskCheckout => 'ಪಾವತಿಗೆ ಮುಂದುವರಿಯಿರಿ';

  @override
  String get kioskApplyDiscount => 'ರಿಯಾಯಿತಿ ಅನ್ವಯಿಸಿ';

  @override
  String get kioskDiscountPercent => 'ಶೇಕಡಾ';

  @override
  String get kioskDiscountAmount => 'ಮೊತ್ತ';

  @override
  String get kioskDiscountValue => 'ರಿಯಾಯಿತಿ ಮೌಲ್ಯ';

  @override
  String get kioskDiscountReason => 'ಕಾರಣ';

  @override
  String get kioskDiscountReasonHint => 'ನಿಯಮಿತ ಗ್ರಾಹಕ';

  @override
  String get kioskDiscountReasonRequired => 'ದಯವಿಟ್ಟು ರಿಯಾಯಿತಿ ಕಾರಣ ನಮೂದಿಸಿ.';

  @override
  String get kioskManagerPinNeededTitle =>
      '10% ಕ್ಕಿಂತ ಹೆಚ್ಚು ರಿಯಾಯಿತಿಗೆ ಮ್ಯಾನೇಜರ್ ಪಿನ್ ಅಗತ್ಯ';

  @override
  String get kioskManagerPinNeededSubtitle => 'ಮ್ಯಾನೇಜರ್ ಪಿನ್ ನಮೂದಿಸಲು ಕೇಳಿ';

  @override
  String get kioskManagerPinHint => 'ಮ್ಯಾನೇಜರ್ 4-ಅಂಕಿಯ ಪಿನ್';

  @override
  String get kioskManagerPinRequired =>
      '10% ಕ್ಕಿಂತ ಹೆಚ್ಚಿನ ರಿಯಾಯಿತಿಗೆ 4-ಅಂಕಿಯ ಮ್ಯಾನೇಜರ್ ಪಿನ್ ಅಗತ್ಯವಿದೆ.';

  @override
  String get kioskIncorrectManagerPin => 'ತಪ್ಪು ಮ್ಯಾನೇಜರ್ ಪಿನ್.';

  @override
  String get kioskVerifying => 'ಪರಿಶೀಲಿಸಲಾಗುತ್ತಿದೆ...';

  @override
  String get kioskHeldSalesTitle => 'ತಡೆಹಿಡಿದ ಮಾರಾಟಗಳು';

  @override
  String get kioskHeldSalesSubtitle =>
      'ಈ ಕೌಂಟರ್‌ನಲ್ಲಿ ತಡೆಹಿಡಿದ ಬಿಲ್ ಮುಂದುವರಿಸಿ ಅಥವಾ ತೆಗೆದುಹಾಕಿ';

  @override
  String get kioskNoHeldSales => 'ಯಾವುದೇ ತಡೆಹಿಡಿದ ಮಾರಾಟಗಳಿಲ್ಲ';

  @override
  String get kioskNoHeldSalesSubtitle =>
      'ಬಿಲ್ ತಡೆಹಿಡಿಯಲು ಮುಖ್ಯ ಪರದೆಯಲ್ಲಿ \"ತಡೆಹಿಡಿಯಿರಿ\" ಬಳಸಿ.';

  @override
  String kioskHeldAt(String time, String items) {
    return 'ತಡೆಹಿಡಿದ ಸಮಯ $time · $items';
  }

  @override
  String get kioskResume => 'ಮುಂದುವರಿಸಿ';

  @override
  String get kioskDiscard => 'ತ್ಯಜಿಸಿ';

  @override
  String get kioskSelectHeldBill => 'ತಡೆಹಿಡಿದ ಬಿಲ್ ಆಯ್ಕೆಮಾಡಿ';

  @override
  String kioskPreview(String items) {
    return 'ಮುನ್ನೋಟ · $items';
  }

  @override
  String get kioskResumeThisBill => 'ಈ ಬಿಲ್ ಮುಂದುವರಿಸಿ';

  @override
  String get kioskPaymentTitle => 'ಪಾವತಿ';

  @override
  String get kioskHowPaying => 'ಗ್ರಾಹಕರು ಹೇಗೆ ಪಾವತಿಸುತ್ತಿದ್ದಾರೆ?';

  @override
  String get kioskAmountTendered => 'ನೀಡಿದ ಮೊತ್ತ';

  @override
  String get kioskExact => 'ಸರಿಯಾದ ಮೊತ್ತ';

  @override
  String get kioskAmountDue => 'ಪಾವತಿಸಬೇಕಾದ ಮೊತ್ತ';

  @override
  String get kioskTendered => 'ನೀಡಿದ ಹಣ';

  @override
  String get kioskChangeDue => 'ಬಾಕಿ ಚಿಲ್ಲರೆ';

  @override
  String get kioskCompleteSale => 'ಮಾರಾಟ ಪೂರ್ಣಗೊಳಿಸಿ';

  @override
  String get kioskCompleting => 'ಪೂರ್ಣಗೊಳಿಸಲಾಗುತ್ತಿದೆ...';

  @override
  String get kioskSaleComplete => 'ಮಾರಾಟ ಪೂರ್ಣಗೊಂಡಿದೆ';

  @override
  String kioskBillSummaryLine(String bill, String time, String method) {
    return 'ಬಿಲ್ $bill · $time · $method';
  }

  @override
  String get kioskTotal => 'ಒಟ್ಟು';

  @override
  String kioskPaidMethod(String method) {
    return 'ಪಾವತಿ ($method)';
  }

  @override
  String get kioskChange => 'ಚಿಲ್ಲರೆ';

  @override
  String get kioskPrintReceipt => 'ರಶೀದಿ ಮುದ್ರಿಸಿ';

  @override
  String get kioskPrintedMessage =>
      'ಸಿಸ್ಟಮ್ ಮುದ್ರಣ ಸಂವಾದಕ್ಕೆ ರಶೀದಿ ಕಳುಹಿಸಲಾಗಿದೆ.';

  @override
  String get kioskNewSale => 'ಹೊಸ ಮಾರಾಟ';

  @override
  String get kioskSettingsTitle => 'ಕಿಯೋಸ್ಕ್ ಸೆಟ್ಟಿಂಗ್‌ಗಳು';

  @override
  String get kioskIdleTimeoutTitle => 'ನಿಷ್ಕ್ರಿಯ ಪಿನ್ ಲಾಕ್ ಸಮಯ';

  @override
  String kioskMinutes(int minutes) {
    return '$minutes ನಿಮಿಷ';
  }

  @override
  String get kioskServerConnection => 'ಸರ್ವರ್ ಸಂಪರ್ಕ';

  @override
  String get navDashboard => 'ಡ್ಯಾಶ್‌ಬೋರ್ಡ್';

  @override
  String get navProducts => 'ಉತ್ಪನ್ನಗಳು';

  @override
  String get navCategories => 'ವರ್ಗಗಳು';

  @override
  String get navInventory => 'ಸ್ಟಾಕ್';

  @override
  String get navSales => 'ಮಾರಾಟಗಳು';

  @override
  String get navReports => 'ವರದಿಗಳು';

  @override
  String get navUsers => 'ಬಳಕೆದಾರರು';

  @override
  String get navAuditLog => 'ಆಡಿಟ್ ಲಾಗ್';

  @override
  String get navSettings => 'ಸೆಟ್ಟಿಂಗ್‌ಗಳು';

  @override
  String get webGlobalSearchHint => 'ಉತ್ಪನ್ನಗಳು, SKU, ಬಾರ್‌ಕೋಡ್ ಹುಡುಕಿ';

  @override
  String get webDashboardSubtitle => 'ಮಾರಾಟ ಮತ್ತು ಸ್ಟಾಕ್ ಸಾರಾಂಶ';

  @override
  String get webTodaysSales => 'ಇಂದಿನ ಮಾರಾಟ';

  @override
  String webSalesRangeDays(int days) {
    return 'ಮಾರಾಟ ($days ದಿನಗಳು)';
  }

  @override
  String get webItemsSold => 'ಮಾರಾಟವಾದ ವಸ್ತುಗಳು';

  @override
  String webAcrossBills(String bills) {
    return '$bills ರಲ್ಲಿ';
  }

  @override
  String get webSalesTotal => 'ಒಟ್ಟು ಮಾರಾಟ';

  @override
  String get webCompletedBills => 'ಪೂರ್ಣಗೊಂಡ ಬಿಲ್‌ಗಳು';

  @override
  String get webLowStockItems => 'ಕಡಿಮೆ ಸ್ಟಾಕ್ ವಸ್ತುಗಳು';

  @override
  String get webReorderSoon => 'ಶೀಘ್ರದಲ್ಲೇ ಮರುಆರ್ಡರ್ ಮಾಡಿ';

  @override
  String get webSalesThisWeek => 'ಈ ವಾರದ ಮಾರಾಟ';

  @override
  String get webDailyRevenue7Days => 'ದೈನಂದಿನ ಆದಾಯ, ಕಳೆದ 7 ದಿನಗಳು';

  @override
  String get webTopProducts => 'ಪ್ರಮುಖ ಉತ್ಪನ್ನಗಳು';

  @override
  String get webRevenueThisWeek => 'ಈ ವಾರದ ಆದಾಯ';

  @override
  String get webLowStockTitle => 'ಕಡಿಮೆ ಸ್ಟಾಕ್';

  @override
  String get webLowStockSubtitle =>
      'ಕನಿಷ್ಠ ಮಟ್ಟದಲ್ಲಿದ್ದ ಅಥವಾ ಅದಕ್ಕಿಂತ ಕಡಿಮೆ ವಸ್ತುಗಳು';

  @override
  String get webAllStocked => 'ಎಲ್ಲಾ ವಸ್ತುಗಳ ಸ್ಟಾಕ್ ಸಾಕಷ್ಟಿದೆ';

  @override
  String get webRecentSales => 'ಇತ್ತೀಚಿನ ಮಾರಾಟಗಳು';

  @override
  String get webLatestBills => 'ಹೊಸ ಬಿಲ್‌ಗಳು';

  @override
  String get webNoSalesYet => 'ಇನ್ನೂ ಯಾವುದೇ ಮಾರಾಟ ದಾಖಲಾಗಿಲ್ಲ';

  @override
  String webCsvPrepared(int rows) {
    return 'CSV ಸಿದ್ಧವಾಗಿದೆ ($rows ಸಾಲುಗಳು).';
  }

  @override
  String webCsvExported(int rows) {
    return 'CSV ರಫ್ತು ಮಾಡಲಾಗಿದೆ ($rows ಬಿಲ್‌ಗಳು).';
  }

  @override
  String get webMyShift => 'ನನ್ನ ಶಿಫ್ಟ್';

  @override
  String get webMySalesToday => 'ಇಂದಿನ ನನ್ನ ಮಾರಾಟ';

  @override
  String get webAverageBill => 'ಸರಾಸರಿ ಬಿಲ್';

  @override
  String get webYourAverage => 'ನಿಮ್ಮ ಸರಾಸರಿ';

  @override
  String get webCashSales => 'ನಗದು ಮಾರಾಟ';

  @override
  String get webCashPaymentsOnly => 'ನಗದು ಪಾವತಿಗಳು ಮಾತ್ರ';

  @override
  String get webMyBills => 'ನನ್ನ ಬಿಲ್‌ಗಳು';

  @override
  String get webNoBillsYet => 'ಇನ್ನೂ ಯಾವುದೇ ಬಿಲ್‌ಗಳು ಪೂರ್ಣಗೊಂಡಿಲ್ಲ';

  @override
  String get webCashierReadOnlyNote =>
      'ಕ್ಯಾಷಿಯರ್‌ಗಳಿಗೆ ಉತ್ಪನ್ನಗಳು ಓದಲು ಮಾತ್ರ. ಬೆಲೆ ಅಥವಾ ಸ್ಟಾಕ್ ಬದಲಾಯಿಸಲು ಸ್ಟಾಕ್ ಕೀಪರ್ ಅಥವಾ ಮಾಲೀಕರನ್ನು ಕೇಳಿ.';

  @override
  String webActiveProductsCount(int count) {
    return '$count ಸಕ್ರಿಯ ಉತ್ಪನ್ನಗಳು';
  }

  @override
  String get webAddProduct => 'ಉತ್ಪನ್ನ ಸೇರಿಸಿ';

  @override
  String get webEditProduct => 'ಉತ್ಪನ್ನ ತಿದ್ದಿ';

  @override
  String get webEditThreshold => 'ಕನಿಷ್ಠ ಮಟ್ಟ ತಿದ್ದಿ';

  @override
  String get webSaveProduct => 'ಉತ್ಪನ್ನ ಉಳಿಸಿ';

  @override
  String get webProductName => 'ಉತ್ಪನ್ನದ ಹೆಸರು';

  @override
  String get webBarcode => 'ಬಾರ್‌ಕೋಡ್';

  @override
  String get webSku => 'SKU';

  @override
  String get webCategory => 'ವರ್ಗ';

  @override
  String get webCostPriceInr => 'ಖರೀದಿ ಬೆಲೆ (₹)';

  @override
  String get webSellPriceInr => 'ಮಾರಾಟ ಬೆಲೆ (₹)';

  @override
  String get webTaxRatePercent => 'ತೆರಿಗೆ ದರ (%)';

  @override
  String get webOpeningStock => 'ಆರಂಭಿಕ ಸ್ಟಾಕ್';

  @override
  String get webLowStockThreshold => 'ಕಡಿಮೆ ಸ್ಟಾಕ್ ಮಿತಿ';

  @override
  String get webDescriptionOptional => 'ವಿವರಣೆ (ಐಚ್ಛಿಕ)';

  @override
  String get webSearchProductsHint => 'ಹೆಸರು, SKU ಅಥವಾ ಬಾರ್‌ಕೋಡ್ ಮೂಲಕ ಹುಡುಕಿ';

  @override
  String get webAllProducts => 'ಎಲ್ಲಾ ಉತ್ಪನ್ನಗಳು';

  @override
  String get webNoMatchingProducts => 'ಹೊಂದಾಣಿಕೆಯ ಉತ್ಪನ್ನಗಳಿಲ್ಲ';

  @override
  String get webColProduct => 'ಉತ್ಪನ್ನ';

  @override
  String get webColCost => 'ಖರೀದಿ';

  @override
  String get webColPrice => 'ಬೆಲೆ';

  @override
  String get webColStock => 'ಸ್ಟಾಕ್';

  @override
  String get webColStatus => 'ಸ್ಥಿತಿ';

  @override
  String get webColActions => 'ಕ್ರಿಯೆಗಳು';

  @override
  String get webDeactivateProductTitle => 'ಉತ್ಪನ್ನ ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಬೇಕೆ?';

  @override
  String webDeactivateProductMessage(String name) {
    return '$name ಅನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಬೇಕೆ?';
  }

  @override
  String get webDeactivate => 'ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಿ';

  @override
  String get webStock => 'ಸ್ಟಾಕ್';

  @override
  String get webInventorySubtitle => 'ಕೈಯಲ್ಲಿರುವ ಸ್ಟಾಕ್, ಮಿತಿಗಳು ಮತ್ತು ಚಲನೆಗಳು';

  @override
  String get webStockValue => 'ಸ್ಟಾಕ್ ಮೌಲ್ಯ';

  @override
  String webAcrossProductsCount(int count) {
    return '$count ಉತ್ಪನ್ನಗಳಲ್ಲಿ';
  }

  @override
  String get webNeedsReorder => 'ಮರುಆರ್ಡರ್ ಅಗತ್ಯವಿದೆ';

  @override
  String get webAtOrBelowThreshold => 'ಮಿತಿಯಲ್ಲಿ ಅಥವಾ ಕಡಿಮೆ';

  @override
  String get webTotalUnits => 'ಒಟ್ಟು ಘಟಕಗಳು';

  @override
  String get webAcrossAllItems => 'ಎಲ್ಲಾ ವಸ್ತುಗಳಲ್ಲಿ';

  @override
  String get webStockLevels => 'ಸ್ಟಾಕ್ ಮಟ್ಟಗಳು';

  @override
  String webAdjustStockTitle(String name) {
    return 'ಸ್ಟಾಕ್ ಹೊಂದಿಸಿ · $name';
  }

  @override
  String get webMovementType => 'ಚಲನೆ ಪ್ರಕಾರ';

  @override
  String get webNewStockCount => 'ಹೊಸ ಸ್ಟಾಕ್ ಎಣಿಕೆ';

  @override
  String get webQuantity => 'ಪ್ರಮಾಣ';

  @override
  String get webReasonOrNote => 'ಕಾರಣ / ಟಿಪ್ಪಣಿ';

  @override
  String get webReasonOrNoteHint => 'ಪೂರೈಕೆದಾರರ ವಿತರಣೆ ಅಥವಾ ಸ್ಟಾಕ್ ಎಣಿಕೆ';

  @override
  String get webSalesSubtitle => 'ಕಿಯೋಸ್ಕ್ ಮತ್ತು ಪೋರ್ಟಲ್‌ನ ಪ್ರತಿಯೊಂದು ಬಿಲ್';

  @override
  String get webAllDates => 'ಎಲ್ಲಾ ದಿನಾಂಕಗಳು';

  @override
  String get webAllPayments => 'ಎಲ್ಲಾ ಪಾವತಿಗಳು';

  @override
  String get webAllCashiers => 'ಎಲ್ಲಾ ಕ್ಯಾಷಿಯರ್‌ಗಳು';

  @override
  String get webTotalSales => 'ಒಟ್ಟು ಮಾರಾಟ';

  @override
  String webFromBills(String bills) {
    return '$bills ನಿಂದ';
  }

  @override
  String get webCashShare => 'ನಗದು ಪಾಲು';

  @override
  String webCashShareDetail(String amount) {
    return 'ನಗದು: $amount';
  }

  @override
  String get webVoidedRefunds => 'ರದ್ದು / ಮರುಪಾವತಿ';

  @override
  String get webExcludedFromTotals => 'ಒಟ್ಟು ಮೊತ್ತದಿಂದ ಹೊರತುಪಡಿಸಲಾಗಿದೆ';

  @override
  String get webBills => 'ಬಿಲ್‌ಗಳು';

  @override
  String get webBillsHint => 'ವಸ್ತುಗಳು ಮತ್ತು ಪಾವತಿ ನೋಡಲು ಬಿಲ್ ಮೇಲೆ ಕ್ಲಿಕ್ ಮಾಡಿ';

  @override
  String get webNoBillsMatch => 'ನಿಮ್ಮ ಫಿಲ್ಟರ್‌ಗಳಿಗೆ ಯಾವುದೇ ಬಿಲ್‌ಗಳಿಲ್ಲ';

  @override
  String get webColBill => 'ಬಿಲ್';

  @override
  String get webColCashier => 'ಕ್ಯಾಷಿಯರ್';

  @override
  String get webColItems => 'ವಸ್ತುಗಳು';

  @override
  String get webColPayment => 'ಪಾವತಿ';

  @override
  String get webColTotal => 'ಒಟ್ಟು';

  @override
  String webBillDialogTitle(String bill, String method) {
    return 'ಬಿಲ್ $bill · $method';
  }

  @override
  String webBillDialogSubtitle(String cashier, String status) {
    return 'ಕ್ಯಾಷಿಯರ್: $cashier · ಸ್ಥಿತಿ: $status';
  }

  @override
  String get webReportsSubtitleStock => 'ಸ್ಟಾಕ್ ಮೌಲ್ಯಮಾಪನ ಮತ್ತು ಎಣಿಕೆಗಳು';

  @override
  String get webReportsSubtitleAdmin => 'ಮಾರಾಟ, ಲಾಭ ಮತ್ತು ಸ್ಟಾಕ್ ವರದಿಗಳು';

  @override
  String get webTabSales => 'ಮಾರಾಟ';

  @override
  String get webTabProfit => 'ಲಾಭ';

  @override
  String get webTabProductPerformance => 'ಉತ್ಪನ್ನ ಕಾರ್ಯಕ್ಷಮತೆ';

  @override
  String get webTabStockValuation => 'ಸ್ಟಾಕ್ ಮೌಲ್ಯಮಾಪನ';

  @override
  String get webRevenue30Days => 'ಆದಾಯ, 30 ದಿನಗಳು';

  @override
  String webActiveDaysCount(int count) {
    return '$count ಸಕ್ರಿಯ ದಿನಗಳು';
  }

  @override
  String get webCashSalesOnly => 'ನಗದು ಮಾರಾಟ ಮಾತ್ರ';

  @override
  String get webExcludesOtherMethods => 'ಕಾರ್ಡ್, ಯುಪಿಐ ಮತ್ತು ಇತರೆ ಹೊರತುಪಡಿಸಿ';

  @override
  String get webUnitsSold => 'ಮಾರಾಟವಾದ ಘಟಕಗಳು';

  @override
  String get webDailySales => 'ದೈನಂದಿನ ಮಾರಾಟ';

  @override
  String get webLast14Days => 'ಕಳೆದ 14 ದಿನಗಳು';

  @override
  String get webSalesByPaymentMethod => 'ಪಾವತಿ ವಿಧಾನದ ಪ್ರಕಾರ ಮಾರಾಟ';

  @override
  String get webColPaymentMethod => 'ಪಾವತಿ ವಿಧಾನ';

  @override
  String get webColBills => 'ಬಿಲ್‌ಗಳು';

  @override
  String get webNoProductSalesYet => 'ಇನ್ನೂ ಯಾವುದೇ ಉತ್ಪನ್ನ ಮಾರಾಟವಾಗಿಲ್ಲ';

  @override
  String get webColUnitsSold => 'ಮಾರಾಟವಾದ ಘಟಕಗಳು';

  @override
  String get webColRevenue => 'ಆದಾಯ';

  @override
  String get webNoStockValuation => 'ಸ್ಟಾಕ್ ಮೌಲ್ಯಮಾಪನ ಲಭ್ಯವಿಲ್ಲ';

  @override
  String get webColCostValue => 'ಖರೀದಿ ಮೌಲ್ಯ';

  @override
  String get webColRetailValue => 'ಚಿಲ್ಲರೆ ಮೌಲ್ಯ';

  @override
  String get webUsersSubtitle => 'ಯಾರು ಲಾಗಿನ್ ಆಗಬಹುದು ಮತ್ತು ಏನು ಮಾಡಬಹುದು';

  @override
  String get webAddUser => 'ಬಳಕೆದಾರರನ್ನು ಸೇರಿಸಿ';

  @override
  String get webAllUsers => 'ಎಲ್ಲಾ ಬಳಕೆದಾರರು';

  @override
  String get webColUser => 'ಬಳಕೆದಾರ';

  @override
  String get webColRole => 'ಪಾತ್ರ';

  @override
  String get webDisplayName => 'ಪ್ರದರ್ಶನ ಹೆಸರು';

  @override
  String get webKioskPinOptional => 'ಕಿಯೋಸ್ಕ್ ಪಿನ್ (ಐಚ್ಛಿಕ)';

  @override
  String get webCreateUser => 'ಬಳಕೆದಾರರನ್ನು ರಚಿಸಿ';

  @override
  String webChangeRoleTitle(String name) {
    return 'ಪಾತ್ರ ಬದಲಿಸಿ · $name';
  }

  @override
  String get webDeactivateUserTitle => 'ಬಳಕೆದಾರರನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಬೇಕೆ?';

  @override
  String get webRoles => 'ಪಾತ್ರಗಳು';

  @override
  String get webRolesSubtitle => 'ಪ್ರತಿ ಪಾತ್ರ ಏನು ಮಾಡಬಹುದು';

  @override
  String get webRoleDescAdmin => 'ಬಳಕೆದಾರರು, ಬೆಲೆಗಳು ಮತ್ತು ವರದಿಗಳ ಸಹಿತ ಎಲ್ಲವೂ';

  @override
  String get webRoleDescCashier => 'ಮಾರಾಟ, ಸ್ಕ್ಯಾನ್, ಪಾವತಿ ಮತ್ತು ರಶೀದಿ ಮುದ್ರಣ';

  @override
  String get webRoleDescStockKeeper =>
      'ಸ್ಟಾಕ್ ಒಳಬರುವಿಕೆ, ಹೊಂದಾಣಿಕೆ ಮತ್ತು ಕಡಿಮೆ ಸ್ಟಾಕ್ ಎಚ್ಚರಿಕೆಗಳು';

  @override
  String get webCategoriesSubtitle =>
      'ಸುಲಭವಾಗಿ ಹುಡುಕಲು ಉತ್ಪನ್ನಗಳನ್ನು ಗುಂಪು ಮಾಡಿ';

  @override
  String get webAddCategory => 'ವರ್ಗ ಸೇರಿಸಿ';

  @override
  String get webRenameCategory => 'ವರ್ಗ ಮರುಹೆಸರಿಸಿ';

  @override
  String get webCategoryName => 'ವರ್ಗದ ಹೆಸರು';

  @override
  String get webAllCategories => 'ಎಲ್ಲಾ ವರ್ಗಗಳು';

  @override
  String get webCategoriesDeleteRule =>
      'ಉತ್ಪನ್ನಗಳಿರುವ ವರ್ಗವನ್ನು ಆ ಉತ್ಪನ್ನಗಳನ್ನು ಸ್ಥಳಾಂತರಿಸುವವರೆಗೆ ಅಳಿಸಲು ಸಾಧ್ಯವಿಲ್ಲ';

  @override
  String get webColProducts => 'ಉತ್ಪನ್ನಗಳು';

  @override
  String get webMoveProductsTooltip => 'ಅಳಿಸುವ ಮೊದಲು ಉತ್ಪನ್ನಗಳನ್ನು ಸ್ಥಳಾಂತರಿಸಿ';

  @override
  String get webDeleteCategoryTitle => 'ವರ್ಗವನ್ನು ಅಳಿಸಬೇಕೆ?';

  @override
  String webDeleteCategoryMessage(String name) {
    return '$name ಅನ್ನು ಅಳಿಸಬೇಕೆ?';
  }

  @override
  String get webSettingsSubtitle =>
      'ಅಂಗಡಿ ವಿವರಗಳು, ರಶೀದಿಗಳು ಮತ್ತು ಡೀಫಾಲ್ಟ್‌ಗಳು';

  @override
  String get webSaveChanges => 'ಬದಲಾವಣೆಗಳನ್ನು ಉಳಿಸಿ';

  @override
  String get webSavingChanges => 'ಉಳಿಸಲಾಗುತ್ತಿದೆ...';

  @override
  String get webSettingsSaved => 'ಸೆಟ್ಟಿಂಗ್‌ಗಳನ್ನು ಉಳಿಸಲಾಗಿದೆ.';

  @override
  String webCouldNotSaveSettings(String error) {
    return 'ಸೆಟ್ಟಿಂಗ್‌ಗಳನ್ನು ಉಳಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ: $error';
  }

  @override
  String get webShopProfile => 'ಅಂಗಡಿ ವಿವರ';

  @override
  String get webShopName => 'ಅಂಗಡಿ ಹೆಸರು';

  @override
  String get webAddress => 'ವಿಳಾಸ';

  @override
  String get webAddressHint => 'ಅಂಗಡಿ ವಿಳಾಸ ನಮೂದಿಸಿ';

  @override
  String get webCurrency => 'ಕರೆನ್ಸಿ';

  @override
  String webCurrencyValue(String code) {
    return '₹ ಭಾರತೀಯ ರೂಪಾಯಿ ($code)';
  }

  @override
  String get webReceipts => 'ರಶೀದಿಗಳು';

  @override
  String get webReceiptFooter => 'ರಶೀದಿ ಅಡಿಟಿಪ್ಪಣಿ';

  @override
  String get webInventoryKioskDefaults => 'ಸ್ಟಾಕ್ ಮತ್ತು ಕಿಯೋಸ್ಕ್ ಡೀಫಾಲ್ಟ್‌ಗಳು';

  @override
  String get webKioskIdleLockMinutes => 'ಕಿಯೋಸ್ಕ್ ನಿಷ್ಕ್ರಿಯ ಲಾಕ್ (ನಿಮಿಷಗಳು)';

  @override
  String get webDevices => 'ಸಾಧನಗಳು';

  @override
  String get webCounter1Kiosk => 'ಕೌಂಟರ್ 1 ಕಿಯೋಸ್ಕ್';

  @override
  String get webCounter1KioskDetail => 'ವಿಂಡೋಸ್ · ಈಗ ತಾನೆ ಸಂಪರ್ಕಿತ';

  @override
  String get webUsbScanner => 'USB ಬಾರ್‌ಕೋಡ್ ಸ್ಕ್ಯಾನರ್';

  @override
  String get webUsbScannerDetail =>
      'ಕೀಬೋರ್ಡ್‌ನಂತೆ ಕಾರ್ಯನಿರ್ವಹಿಸುತ್ತದೆ · ಸೆಟಪ್ ಅಗತ್ಯವಿಲ್ಲ';

  @override
  String get webAuditSubtitle =>
      'ಪ್ರತಿ ಬೆಲೆ, ಸ್ಟಾಕ್ ಮತ್ತು ರದ್ದುಗೊಂಡ ಮಾರಾಟದ ಬದಲಾವಣೆ, ಯಾರು ಮಾಡಿದರು ಎಂಬುದರೊಂದಿಗೆ';

  @override
  String get webFilterPrices => 'ಬೆಲೆಗಳು';

  @override
  String get webFilterStock => 'ಸ್ಟಾಕ್';

  @override
  String get webFilterVoidedSales => 'ರದ್ದುಗೊಂಡ ಮಾರಾಟ';

  @override
  String get webFilterUsers => 'ಬಳಕೆದಾರರು';

  @override
  String get webActivity => 'ಚಟುವಟಿಕೆ';

  @override
  String get webNoAuditEvents => 'ಯಾವುದೇ ಆಡಿಟ್ ಘಟನೆಗಳಿಲ್ಲ';

  @override
  String get webColTime => 'ಸಮಯ';

  @override
  String get webColAction => 'ಕ್ರಿಯೆ';

  @override
  String get webColDetail => 'ವಿವರ';

  @override
  String get mobilePriceCheck => 'ಬೆಲೆ ಪರಿಶೀಲನೆ';

  @override
  String get mobileCounterStock => 'ಕೌಂಟರ್ ಸ್ಟಾಕ್';

  @override
  String get mobileScanBarcode => 'ಬಾರ್‌ಕೋಡ್ ಸ್ಕ್ಯಾನ್ ಮಾಡಿ';

  @override
  String get mobileSearchProducts => 'ಉತ್ಪನ್ನಗಳನ್ನು ಹುಡುಕಿ';

  @override
  String get mobileScannedToday => 'ಇಂದು ಸ್ಕ್ಯಾನ್ ಮಾಡಿದ್ದು';

  @override
  String get mobileRecentlyScanned => 'ಇತ್ತೀಚೆಗೆ ಸ್ಕ್ಯಾನ್ ಮಾಡಿದ್ದು';

  @override
  String get mobileNoCachedProducts => 'ಇನ್ನೂ ಯಾವುದೇ ಉತ್ಪನ್ನಗಳಿಲ್ಲ';

  @override
  String get mobileNoCachedSubtitle =>
      'ಬಾರ್‌ಕೋಡ್ ಸ್ಕ್ಯಾನ್ ಮಾಡಿ ಅಥವಾ ರಿಫ್ರೆಶ್ ಮಾಡಲು ಕೆಳಗೆ ಎಳೆಯಿರಿ.';

  @override
  String get mobilePointCamera => 'ಕ್ಯಾಮೆರಾವನ್ನು ಬಾರ್‌ಕೋಡ್ ಕಡೆಗೆ ಹಿಡಿಯಿರಿ';

  @override
  String get mobileTorchOn => 'ಟಾರ್ಚ್ ಆನ್';

  @override
  String get mobileTorchOff => 'ಟಾರ್ಚ್ ಆಫ್';

  @override
  String get mobileEnterSku => 'SKU ನಮೂದಿಸಿ';

  @override
  String get mobileEnterSkuTitle => 'SKU ಅಥವಾ ಬಾರ್‌ಕೋಡ್ ನಮೂದಿಸಿ';

  @override
  String get mobileEnterSkuHint => 'ಉದಾ. 884021';

  @override
  String get mobileLookUp => 'ಹುಡುಕಿ';

  @override
  String get mobileNotFound => 'ಕಂಡುಬಂದಿಲ್ಲ';

  @override
  String mobileNotFoundDetail(String code) {
    return '\"$code\" ಗೆ ಯಾವುದೇ ಉತ್ಪನ್ನ ಹೊಂದಾಣಿಕೆಯಾಗಿಲ್ಲ.';
  }

  @override
  String get mobileSearchBySkuOrName => 'SKU ಅಥವಾ ಹೆಸರಿನಿಂದ ಹುಡುಕಿ';

  @override
  String get mobileLastScan => 'ಕೊನೆಯ ಸ್ಕ್ಯಾನ್';

  @override
  String get mobileProductTitle => 'ಉತ್ಪನ್ನ';

  @override
  String mobileCostLabel(String amount) {
    return 'ಖರೀದಿ $amount';
  }

  @override
  String get mobileOnHand => 'ಕೈಯಲ್ಲಿರುವ ಸ್ಟಾಕ್';

  @override
  String mobileThresholdLabel(int count) {
    return 'ಕಡಿಮೆ ಸ್ಟಾಕ್ ಮಿತಿ $count';
  }

  @override
  String get mobileRecentMovements => 'ಇತ್ತೀಚಿನ ಚಲನೆಗಳು';

  @override
  String get mobileNoRecentMovements => 'ಇತ್ತೀಚಿನ ಚಲನೆಗಳಿಲ್ಲ';

  @override
  String mobileBalanceLabel(int count) {
    return 'ಬಾಕಿ $count';
  }

  @override
  String get mobileStockInTitle => 'ಸ್ಟಾಕ್ ಒಳಬರುವಿಕೆ';

  @override
  String mobileInStockNow(int count) {
    return 'ಈಗ $count ಸ್ಟಾಕ್‌ನಲ್ಲಿದೆ';
  }

  @override
  String get mobileNoteOptional => 'ಟಿಪ್ಪಣಿ (ಐಚ್ಛಿಕ)';

  @override
  String get mobileAddNoteHint => 'ಟಿಪ್ಪಣಿ ಸೇರಿಸಿ';

  @override
  String mobileStockInSaved(int count) {
    return 'ಉಳಿಸಲಾಗಿದೆ! ಹೊಸ ಸ್ಟಾಕ್ ಎಣಿಕೆ: $count';
  }

  @override
  String get mobileSaveStockIn => 'ಸ್ಟಾಕ್ ಒಳಬರುವಿಕೆ ಉಳಿಸಿ';

  @override
  String mobileLowStockThresholdCount(int count, int threshold) {
    return '$count ಬಾಕಿ · ಮಿತಿ $threshold';
  }

  @override
  String mobileLowStockCountSummary(int count) {
    return 'ಮಿತಿಯಲ್ಲಿ ಅಥವಾ ಕಡಿಮೆ ಇರುವ $count ವಸ್ತುಗಳು';
  }

  @override
  String get mobileFilterLow => 'ಕಡಿಮೆ';

  @override
  String get mobileFilterOut => 'ಖಾಲಿ';

  @override
  String get mobileServer => 'ಸರ್ವರ್';

  @override
  String get mobileServerAddress => 'ಸರ್ವರ್ ವಿಳಾಸ';

  @override
  String get mobileChangeServer => 'ಸರ್ವರ್ ಬದಲಿಸಿ';

  @override
  String mobileServerDisplay(String url) {
    return 'ಸರ್ವರ್: $url';
  }

  @override
  String get mobileScanner => 'ಸ್ಕ್ಯಾನರ್';

  @override
  String get mobilePhoneCamera => 'ಫೋನ್ ಕ್ಯಾಮೆರಾ';

  @override
  String get mobileDefault => 'ಡೀಫಾಲ್ಟ್';

  @override
  String get mobileBluetoothScanner => 'ಬ್ಲೂಟೂತ್ ಸ್ಕ್ಯಾನರ್';

  @override
  String get mobileNotPaired => 'ಜೋಡಿಸಲಾಗಿಲ್ಲ';

  @override
  String mobileDefaultThresholdUnits(int count) {
    return '$count ಘಟಕಗಳು';
  }

  @override
  String get mobileAccount => 'ಖಾತೆ';

  @override
  String mobileSignedInAs(String name) {
    return '$name ಆಗಿ ಲಾಗಿನ್ ಆಗಿದ್ದೀರಿ';
  }

  @override
  String mobileRoleLabel(String role) {
    return 'ಪಾತ್ರ: $role';
  }

  @override
  String mobileVersion(String version) {
    return 'ಆವೃತ್ತಿ $version';
  }

  @override
  String get mobileNoConnection => 'ಸಂಪರ್ಕವಿಲ್ಲ';

  @override
  String mobileOfflineSyncDetail(String time) {
    return '$time ರಿಂದ ಸ್ಟಾಕ್ ತೋರಿಸಲಾಗುತ್ತಿದೆ. ಆನ್‌ಲೈನ್‌ಗೆ ಬಂದಾಗ ಬದಲಾವಣೆಗಳು ಸಿಂಕ್ ಆಗುತ್ತವೆ.';
  }

  @override
  String get mobileOfflineEarlier => 'ಹಿಂದಿನ';

  @override
  String get mobileOfflineStockBlocked =>
      'ಸಂಪರ್ಕವಿಲ್ಲ. ಆನ್‌ಲೈನ್‌ಗೆ ಬಂದಾಗ ಮಾತ್ರ ಸ್ಟಾಕ್ ಬದಲಾವಣೆಗಳನ್ನು ಉಳಿಸಬಹುದು.';

  @override
  String get errNetwork =>
      'ಸರ್ವರ್ ಸಂಪರ್ಕಿಸಲು ಸಾಧ್ಯವಾಗುತ್ತಿಲ್ಲ. ನಿಮ್ಮ ನೆಟ್‌ವರ್ಕ್ ಪರಿಶೀಲಿಸಿ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get errUnauthorized =>
      'ನಿಮ್ಮ ಸೆಷನ್ ಅವಧಿ ಮುಗಿದಿದೆ. ದಯವಿಟ್ಟು ಮತ್ತೆ ಲಾಗಿನ್ ಆಗಿ.';

  @override
  String get errForbidden => 'ಈ ಕ್ರಿಯೆಯನ್ನು ಮಾಡಲು ನಿಮಗೆ ಅನುಮತಿ ಇಲ್ಲ.';

  @override
  String get errInvalidCredentials =>
      'ತಪ್ಪು ಬಳಕೆದಾರ ಹೆಸರು, ಪಾಸ್‌ವರ್ಡ್ ಅಥವಾ ಪಿನ್.';

  @override
  String get errRateLimited =>
      'ಹಲವು ಬಾರಿ ತಪ್ಪು ಲಾಗಿನ್ ಪ್ರಯತ್ನಗಳಾಗಿವೆ. 15 ನಿಮಿಷಗಳ ನಂತರ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get errStockInsufficient => 'ಈ ಬದಲಾವಣೆಗೆ ಸಾಕಷ್ಟು ಸ್ಟಾಕ್ ಲಭ್ಯವಿಲ್ಲ.';

  @override
  String get errSaleUnderpayment =>
      'ನೀಡಿದ ಮೊತ್ತ ಪಾವತಿಸಬೇಕಾದ ಮೊತ್ತಕ್ಕಿಂತ ಕಡಿಮೆಯಿದೆ.';

  @override
  String get errDuplicateSku => 'ಈ SKU ಹೊಂದಿರುವ ಉತ್ಪನ್ನ ಈಗಾಗಲೇ ಇದೆ.';

  @override
  String get errDuplicateBarcode => 'ಈ ಬಾರ್‌ಕೋಡ್ ಹೊಂದಿರುವ ಉತ್ಪನ್ನ ಈಗಾಗಲೇ ಇದೆ.';

  @override
  String get errCategoryNotEmpty =>
      'ಅಳಿಸುವ ಮೊದಲು ಈ ವರ್ಗದಲ್ಲಿರುವ ಉತ್ಪನ್ನಗಳನ್ನು ಸ್ಥಳಾಂತರಿಸಿ ಅಥವಾ ತೆಗೆಯಿರಿ.';

  @override
  String get errDuplicateUsername => 'ಈ ಬಳಕೆದಾರ ಹೆಸರು ಈಗಾಗಲೇ ಬಳಕೆಯಲ್ಲಿದೆ.';

  @override
  String get errCannotDeactivateSelf =>
      'ನಿಮ್ಮ ಸ್ವಂತ ಖಾತೆಯನ್ನು ನೀವೇ ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಲು ಸಾಧ್ಯವಿಲ್ಲ.';

  @override
  String get errProductNotFound => 'ಉತ್ಪನ್ನ ಕಂಡುಬಂದಿಲ್ಲ.';

  @override
  String get errCategoryNotFound => 'ವರ್ಗ ಕಂಡುಬಂದಿಲ್ಲ.';

  @override
  String get errCategoryDuplicate => 'ಈ ಹೆಸರಿನ ವರ್ಗ ಈಗಾಗಲೇ ಇದೆ.';

  @override
  String get errCategoryNameRequired => 'ವರ್ಗದ ಹೆಸರು ಅಗತ್ಯವಿದೆ.';

  @override
  String get errProductRequiredFields => 'ಉತ್ಪನ್ನದ ಹೆಸರು ಮತ್ತು SKU ಅಗತ್ಯವಿದೆ.';

  @override
  String get errProductNegativeValues =>
      'ಬೆಲೆಗಳು ಮತ್ತು ಸ್ಟಾಕ್ ಪ್ರಮಾಣ ಋಣಾತ್ಮಕವಾಗಿರಬಾರದು.';

  @override
  String get errStockNegativeQuantity => 'ಪ್ರಮಾಣ ಋಣಾತ್ಮಕವಾಗಿರಬಾರದು.';

  @override
  String get errStockZeroQuantity => 'ಪ್ರಮಾಣ ಸೊನ್ನೆಗಿಂತ ಹೆಚ್ಚಿರಬೇಕು.';

  @override
  String get errSaleLinesRequired => 'ಮಾರಾಟಕ್ಕೆ ಕನಿಷ್ಠ ಒಂದು ವಸ್ತುವನ್ನು ಸೇರಿಸಿ.';

  @override
  String get errSaleProductInactive =>
      'ಆಯ್ಕೆಮಾಡಿದ ಒಂದು ಅಥವಾ ಹೆಚ್ಚಿನ ಉತ್ಪನ್ನಗಳು ನಿಷ್ಕ್ರಿಯವಾಗಿವೆ.';

  @override
  String get errSaleVoidReasonRequired =>
      'ಈ ಮಾರಾಟವನ್ನು ರದ್ದುಗೊಳಿಸಲು ಕಾರಣವನ್ನು ನಮೂದಿಸಿ.';

  @override
  String get errSaleAlreadyVoided => 'ಈ ಮಾರಾಟವನ್ನು ಈಗಾಗಲೇ ರದ್ದುಗೊಳಿಸಲಾಗಿದೆ.';

  @override
  String get errSettingsRequired => 'ಅಂಗಡಿ ಹೆಸರು ಮತ್ತು ಕರೆನ್ಸಿ ಕೋಡ್ ಅಗತ್ಯವಿದೆ.';

  @override
  String get errSettingsInvalid =>
      'ತೆರಿಗೆ ದರ, ಮಿತಿ ಮತ್ತು ಐಡಲ್ ಲಾಕ್ ನಿಮಿಷಗಳು ಮಾನ್ಯವಾಗಿರಬೇಕು.';

  @override
  String get errUserFieldsRequired =>
      'ಬಳಕೆದಾರ ಹೆಸರು, ಪ್ರದರ್ಶನ ಹೆಸರು ಮತ್ತು ಪಾಸ್‌ವರ್ಡ್ ಅಗತ್ಯವಿದೆ.';

  @override
  String get errUnknown => 'ಏನೋ ತಪ್ಪಾಗಿದೆ. ದಯವಿಟ್ಟು ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get timeJustNow => 'ಈಗಷ್ಟೇ';

  @override
  String timeMinutesAgo(int minutes) {
    return '$minutes ನಿಮಿಷ ಹಿಂದೆ';
  }

  @override
  String timeHoursAgo(int hours) {
    return '$hours ಗಂಟೆ ಹಿಂದೆ';
  }

  @override
  String get webSalesTrend30Days => '30 ದಿನಗಳ ಮಾರಾಟ ಪ್ರವೃತ್ತಿ';

  @override
  String get webDailyRevenue30Days => 'ದೈನಂದಿನ ಆದಾಯ, ಕಳೆದ 30 ದಿನಗಳು';

  @override
  String get webStockHealth => 'ಸ್ಟಾಕ್ ಸ್ಥಿತಿ';

  @override
  String get webOverallCatalog => 'ಒಟ್ಟಾರೆ ಉತ್ಪನ್ನಗಳ ಸ್ಥಿತಿ';

  @override
  String get webPaymentMix => 'ಪಾವತಿ ವಿಧಾನಗಳ ಹಂಚಿಕೆ';

  @override
  String get webLast30Days => 'ಕಳೆದ 30 ದಿನಗಳು';

  @override
  String get webTopProductsChart => 'ಆದಾಯದ ಪ್ರಕಾರ ಟಾಪ್ ಉತ್ಪನ್ನಗಳು';

  @override
  String get webStockByCategory => 'ವರ್ಗದ ಪ್ರಕಾರ ಸ್ಟಾಕ್ ಮೌಲ್ಯ';
}
