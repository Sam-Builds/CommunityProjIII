import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_kn.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('kn'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Shop POS'**
  String get appTitle;

  /// No description provided for @languageSwitchLabel.
  ///
  /// In en, this message translates to:
  /// **'English / ಕನ್ನಡ'**
  String get languageSwitchLabel;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageKannada.
  ///
  /// In en, this message translates to:
  /// **'ಕನ್ನಡ'**
  String get languageKannada;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonRetrying.
  ///
  /// In en, this message translates to:
  /// **'Retrying...'**
  String get commonRetrying;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get commonClear;

  /// No description provided for @commonSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get commonSignIn;

  /// No description provided for @commonSigningIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in...'**
  String get commonSigningIn;

  /// No description provided for @commonSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get commonSignOut;

  /// No description provided for @commonSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get commonSaving;

  /// No description provided for @commonExportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get commonExportCsv;

  /// No description provided for @commonAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get commonAll;

  /// No description provided for @commonSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get commonSearch;

  /// No description provided for @commonHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get commonHome;

  /// No description provided for @commonScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get commonScan;

  /// No description provided for @commonSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get commonSettings;

  /// No description provided for @commonActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get commonActive;

  /// No description provided for @commonInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get commonInactive;

  /// No description provided for @commonConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get commonConnected;

  /// No description provided for @commonOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get commonOffline;

  /// No description provided for @commonToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get commonToday;

  /// No description provided for @commonYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get commonYesterday;

  /// No description provided for @commonDaysCount.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String commonDaysCount(int days);

  /// No description provided for @commonItemCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 items} =1{1 item} other{{count} items}}'**
  String commonItemCount(int count);

  /// No description provided for @commonBillCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 bills} =1{1 bill} other{{count} bills}}'**
  String commonBillCount(int count);

  /// No description provided for @commonInStockCount.
  ///
  /// In en, this message translates to:
  /// **'{count} in stock'**
  String commonInStockCount(int count);

  /// No description provided for @commonLeftCount.
  ///
  /// In en, this message translates to:
  /// **'{count} left'**
  String commonLeftCount(int count);

  /// No description provided for @commonMinThreshold.
  ///
  /// In en, this message translates to:
  /// **'Min {count}'**
  String commonMinThreshold(int count);

  /// No description provided for @statusInStock.
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get statusInStock;

  /// No description provided for @statusLowStock.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get statusLowStock;

  /// No description provided for @statusOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get statusOutOfStock;

  /// No description provided for @paymentCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get paymentCash;

  /// No description provided for @paymentCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get paymentCard;

  /// No description provided for @paymentUpi.
  ///
  /// In en, this message translates to:
  /// **'UPI'**
  String get paymentUpi;

  /// No description provided for @paymentOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get paymentOther;

  /// No description provided for @saleStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get saleStatusCompleted;

  /// No description provided for @saleStatusRefunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get saleStatusRefunded;

  /// No description provided for @saleStatusVoided.
  ///
  /// In en, this message translates to:
  /// **'Voided'**
  String get saleStatusVoided;

  /// No description provided for @roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// No description provided for @roleCashier.
  ///
  /// In en, this message translates to:
  /// **'Cashier'**
  String get roleCashier;

  /// No description provided for @roleStockKeeper.
  ///
  /// In en, this message translates to:
  /// **'Stock keeper'**
  String get roleStockKeeper;

  /// No description provided for @movementIn.
  ///
  /// In en, this message translates to:
  /// **'Stock in'**
  String get movementIn;

  /// No description provided for @movementOut.
  ///
  /// In en, this message translates to:
  /// **'Stock out'**
  String get movementOut;

  /// No description provided for @movementAdjust.
  ///
  /// In en, this message translates to:
  /// **'Adjust'**
  String get movementAdjust;

  /// No description provided for @reasonOpeningStock.
  ///
  /// In en, this message translates to:
  /// **'Opening stock'**
  String get reasonOpeningStock;

  /// No description provided for @reasonStockIn.
  ///
  /// In en, this message translates to:
  /// **'Received from supplier'**
  String get reasonStockIn;

  /// No description provided for @reasonSale.
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get reasonSale;

  /// No description provided for @reasonAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Stock count adjustment'**
  String get reasonAdjustment;

  /// No description provided for @reasonVoidReturn.
  ///
  /// In en, this message translates to:
  /// **'Void return'**
  String get reasonVoidReturn;

  /// No description provided for @reasonRefundReturn.
  ///
  /// In en, this message translates to:
  /// **'Customer return'**
  String get reasonRefundReturn;

  /// No description provided for @scanFieldHint.
  ///
  /// In en, this message translates to:
  /// **'Scan barcode or type SKU / product name'**
  String get scanFieldHint;

  /// No description provided for @kioskScanFieldHint.
  ///
  /// In en, this message translates to:
  /// **'Scan barcode or type SKU'**
  String get kioskScanFieldHint;

  /// No description provided for @tooltipDecreaseQty.
  ///
  /// In en, this message translates to:
  /// **'Decrease quantity'**
  String get tooltipDecreaseQty;

  /// No description provided for @tooltipIncreaseQty.
  ///
  /// In en, this message translates to:
  /// **'Increase quantity'**
  String get tooltipIncreaseQty;

  /// No description provided for @tooltipRemoveItem.
  ///
  /// In en, this message translates to:
  /// **'Remove item'**
  String get tooltipRemoveItem;

  /// No description provided for @tooltipEditProduct.
  ///
  /// In en, this message translates to:
  /// **'Edit product'**
  String get tooltipEditProduct;

  /// No description provided for @tooltipDeactivateProduct.
  ///
  /// In en, this message translates to:
  /// **'Deactivate product'**
  String get tooltipDeactivateProduct;

  /// No description provided for @tooltipLockScreen.
  ///
  /// In en, this message translates to:
  /// **'Lock screen'**
  String get tooltipLockScreen;

  /// No description provided for @tooltipLightMode.
  ///
  /// In en, this message translates to:
  /// **'Switch to light mode'**
  String get tooltipLightMode;

  /// No description provided for @tooltipDarkMode.
  ///
  /// In en, this message translates to:
  /// **'Switch to dark mode'**
  String get tooltipDarkMode;

  /// No description provided for @tooltipLowStockAlerts.
  ///
  /// In en, this message translates to:
  /// **'Low stock alerts'**
  String get tooltipLowStockAlerts;

  /// No description provided for @authUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get authUsername;

  /// No description provided for @authEnterUsername.
  ///
  /// In en, this message translates to:
  /// **'Enter username'**
  String get authEnterUsername;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authEnterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter password'**
  String get authEnterPassword;

  /// No description provided for @authPin.
  ///
  /// In en, this message translates to:
  /// **'PIN'**
  String get authPin;

  /// No description provided for @authEnterPin.
  ///
  /// In en, this message translates to:
  /// **'••••'**
  String get authEnterPin;

  /// No description provided for @authKeepSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Keep me signed in on this device'**
  String get authKeepSignedIn;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgotPassword;

  /// No description provided for @authForgotPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Ask your store admin to reset your password.'**
  String get authForgotPasswordHint;

  /// No description provided for @authEnterCredentialsError.
  ///
  /// In en, this message translates to:
  /// **'Enter username and password.'**
  String get authEnterCredentialsError;

  /// No description provided for @authEnterPinCredentialsError.
  ///
  /// In en, this message translates to:
  /// **'Enter username and PIN.'**
  String get authEnterPinCredentialsError;

  /// No description provided for @authCounterSignIn.
  ///
  /// In en, this message translates to:
  /// **'Counter sign-in'**
  String get authCounterSignIn;

  /// No description provided for @authConnectedToServer.
  ///
  /// In en, this message translates to:
  /// **'Connected to server'**
  String get authConnectedToServer;

  /// No description provided for @authUseDifferentAccount.
  ///
  /// In en, this message translates to:
  /// **'Use a different account'**
  String get authUseDifferentAccount;

  /// No description provided for @authSignInWithPin.
  ///
  /// In en, this message translates to:
  /// **'Sign in with 4-digit PIN'**
  String get authSignInWithPin;

  /// No description provided for @authWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get authWelcomeBack;

  /// No description provided for @authMobileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to check stock and prices'**
  String get authMobileSubtitle;

  /// No description provided for @authPortalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Inventory, billing and sales for small shops'**
  String get authPortalSubtitle;

  /// No description provided for @authPortalFooter.
  ///
  /// In en, this message translates to:
  /// **'Sign in to manage stock, prices, and sales.'**
  String get authPortalFooter;

  /// No description provided for @kioskEnterYourPin.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN'**
  String get kioskEnterYourPin;

  /// No description provided for @kioskIncorrectPin.
  ///
  /// In en, this message translates to:
  /// **'Incorrect PIN. Try again.'**
  String get kioskIncorrectPin;

  /// No description provided for @kioskCounterPlatform.
  ///
  /// In en, this message translates to:
  /// **'{counter} · {platform} kiosk'**
  String kioskCounterPlatform(String counter, String platform);

  /// No description provided for @kioskHeldButton.
  ///
  /// In en, this message translates to:
  /// **'Held'**
  String get kioskHeldButton;

  /// No description provided for @kioskHeldButtonCount.
  ///
  /// In en, this message translates to:
  /// **'Held ({count})'**
  String kioskHeldButtonCount(int count);

  /// No description provided for @kioskShiftOpenBadge.
  ///
  /// In en, this message translates to:
  /// **'Shift open'**
  String get kioskShiftOpenBadge;

  /// No description provided for @kioskOpenShift.
  ///
  /// In en, this message translates to:
  /// **'Open shift'**
  String get kioskOpenShift;

  /// No description provided for @kioskCloseShift.
  ///
  /// In en, this message translates to:
  /// **'Close shift'**
  String get kioskCloseShift;

  /// No description provided for @kioskShiftAlreadyOpen.
  ///
  /// In en, this message translates to:
  /// **'Shift already open'**
  String get kioskShiftAlreadyOpen;

  /// No description provided for @kioskOpenShiftSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Count the cash in the drawer before the first sale.'**
  String get kioskOpenShiftSubtitle;

  /// No description provided for @kioskStartingCash.
  ///
  /// In en, this message translates to:
  /// **'Starting cash'**
  String get kioskStartingCash;

  /// No description provided for @kioskOpenedBy.
  ///
  /// In en, this message translates to:
  /// **'Opened by {name}'**
  String kioskOpenedBy(String name);

  /// No description provided for @kioskNoShiftOpen.
  ///
  /// In en, this message translates to:
  /// **'No shift currently open'**
  String get kioskNoShiftOpen;

  /// No description provided for @kioskExpectedCash.
  ///
  /// In en, this message translates to:
  /// **'Expected cash'**
  String get kioskExpectedCash;

  /// No description provided for @kioskCountedCash.
  ///
  /// In en, this message translates to:
  /// **'Counted cash'**
  String get kioskCountedCash;

  /// No description provided for @kioskDifference.
  ///
  /// In en, this message translates to:
  /// **'Difference'**
  String get kioskDifference;

  /// No description provided for @kioskOfflineBanner.
  ///
  /// In en, this message translates to:
  /// **'Offline: server unreachable. New sales are blocked until connection is restored.'**
  String get kioskOfflineBanner;

  /// No description provided for @kioskNoShiftBanner.
  ///
  /// In en, this message translates to:
  /// **'No shift is open. Open a shift before completing sales.'**
  String get kioskNoShiftBanner;

  /// No description provided for @kioskNoProductFound.
  ///
  /// In en, this message translates to:
  /// **'No product found for \"{code}\".'**
  String kioskNoProductFound(String code);

  /// No description provided for @kioskInsufficientStockTitle.
  ///
  /// In en, this message translates to:
  /// **'Insufficient stock'**
  String get kioskInsufficientStockTitle;

  /// No description provided for @kioskInsufficientStockMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} only has {count} in stock. Add anyway?'**
  String kioskInsufficientStockMessage(String name, int count);

  /// No description provided for @kioskOverride.
  ///
  /// In en, this message translates to:
  /// **'Override'**
  String get kioskOverride;

  /// No description provided for @kioskClearSaleTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear sale?'**
  String get kioskClearSaleTitle;

  /// No description provided for @kioskClearSaleMessage.
  ///
  /// In en, this message translates to:
  /// **'Remove all items from the current cart?'**
  String get kioskClearSaleMessage;

  /// No description provided for @kioskClearSale.
  ///
  /// In en, this message translates to:
  /// **'Clear sale'**
  String get kioskClearSale;

  /// No description provided for @kioskHoldSale.
  ///
  /// In en, this message translates to:
  /// **'Hold sale'**
  String get kioskHoldSale;

  /// No description provided for @kioskDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get kioskDiscount;

  /// No description provided for @kioskCartTitle.
  ///
  /// In en, this message translates to:
  /// **'Cart · {items}'**
  String kioskCartTitle(String items);

  /// No description provided for @kioskCartEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Cart is empty'**
  String get kioskCartEmptyTitle;

  /// No description provided for @kioskCartEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Scan a barcode or search by name/SKU above.'**
  String get kioskCartEmptySubtitle;

  /// No description provided for @kioskSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get kioskSummary;

  /// No description provided for @kioskItemsLabel.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get kioskItemsLabel;

  /// No description provided for @kioskSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get kioskSubtotal;

  /// No description provided for @kioskTax.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get kioskTax;

  /// No description provided for @kioskTotalDue.
  ///
  /// In en, this message translates to:
  /// **'Total due'**
  String get kioskTotalDue;

  /// No description provided for @kioskCheckout.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get kioskCheckout;

  /// No description provided for @kioskApplyDiscount.
  ///
  /// In en, this message translates to:
  /// **'Apply discount'**
  String get kioskApplyDiscount;

  /// No description provided for @kioskDiscountPercent.
  ///
  /// In en, this message translates to:
  /// **'Percent'**
  String get kioskDiscountPercent;

  /// No description provided for @kioskDiscountAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get kioskDiscountAmount;

  /// No description provided for @kioskDiscountValue.
  ///
  /// In en, this message translates to:
  /// **'Discount value'**
  String get kioskDiscountValue;

  /// No description provided for @kioskDiscountReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get kioskDiscountReason;

  /// No description provided for @kioskDiscountReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Loyalty customer'**
  String get kioskDiscountReasonHint;

  /// No description provided for @kioskDiscountReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a discount reason.'**
  String get kioskDiscountReasonRequired;

  /// No description provided for @kioskManagerPinNeededTitle.
  ///
  /// In en, this message translates to:
  /// **'Manager PIN needed above 10%'**
  String get kioskManagerPinNeededTitle;

  /// No description provided for @kioskManagerPinNeededSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ask a manager to enter their PIN'**
  String get kioskManagerPinNeededSubtitle;

  /// No description provided for @kioskManagerPinHint.
  ///
  /// In en, this message translates to:
  /// **'Manager 4-digit PIN'**
  String get kioskManagerPinHint;

  /// No description provided for @kioskManagerPinRequired.
  ///
  /// In en, this message translates to:
  /// **'Manager PIN (4 digits) is required above 10%.'**
  String get kioskManagerPinRequired;

  /// No description provided for @kioskIncorrectManagerPin.
  ///
  /// In en, this message translates to:
  /// **'Incorrect manager PIN.'**
  String get kioskIncorrectManagerPin;

  /// No description provided for @kioskVerifying.
  ///
  /// In en, this message translates to:
  /// **'Verifying...'**
  String get kioskVerifying;

  /// No description provided for @kioskHeldSalesTitle.
  ///
  /// In en, this message translates to:
  /// **'Held sales'**
  String get kioskHeldSalesTitle;

  /// No description provided for @kioskHeldSalesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Resume a held bill on this counter, or discard it'**
  String get kioskHeldSalesSubtitle;

  /// No description provided for @kioskNoHeldSales.
  ///
  /// In en, this message translates to:
  /// **'No held sales'**
  String get kioskNoHeldSales;

  /// No description provided for @kioskNoHeldSalesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use \"Hold sale\" on the main screen to park a bill.'**
  String get kioskNoHeldSalesSubtitle;

  /// No description provided for @kioskHeldAt.
  ///
  /// In en, this message translates to:
  /// **'Held {time} · {items}'**
  String kioskHeldAt(String time, String items);

  /// No description provided for @kioskResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get kioskResume;

  /// No description provided for @kioskDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get kioskDiscard;

  /// No description provided for @kioskSelectHeldBill.
  ///
  /// In en, this message translates to:
  /// **'Select a held bill'**
  String get kioskSelectHeldBill;

  /// No description provided for @kioskPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview · {items}'**
  String kioskPreview(String items);

  /// No description provided for @kioskResumeThisBill.
  ///
  /// In en, this message translates to:
  /// **'Resume this bill'**
  String get kioskResumeThisBill;

  /// No description provided for @kioskPaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get kioskPaymentTitle;

  /// No description provided for @kioskHowPaying.
  ///
  /// In en, this message translates to:
  /// **'How is the customer paying?'**
  String get kioskHowPaying;

  /// No description provided for @kioskAmountTendered.
  ///
  /// In en, this message translates to:
  /// **'Amount tendered'**
  String get kioskAmountTendered;

  /// No description provided for @kioskExact.
  ///
  /// In en, this message translates to:
  /// **'Exact'**
  String get kioskExact;

  /// No description provided for @kioskAmountDue.
  ///
  /// In en, this message translates to:
  /// **'Amount due'**
  String get kioskAmountDue;

  /// No description provided for @kioskTendered.
  ///
  /// In en, this message translates to:
  /// **'Tendered'**
  String get kioskTendered;

  /// No description provided for @kioskChangeDue.
  ///
  /// In en, this message translates to:
  /// **'Change due'**
  String get kioskChangeDue;

  /// No description provided for @kioskCompleteSale.
  ///
  /// In en, this message translates to:
  /// **'Complete sale'**
  String get kioskCompleteSale;

  /// No description provided for @kioskCompleting.
  ///
  /// In en, this message translates to:
  /// **'Completing...'**
  String get kioskCompleting;

  /// No description provided for @kioskSaleComplete.
  ///
  /// In en, this message translates to:
  /// **'Sale complete'**
  String get kioskSaleComplete;

  /// No description provided for @kioskBillSummaryLine.
  ///
  /// In en, this message translates to:
  /// **'Bill {bill} · {time} · {method}'**
  String kioskBillSummaryLine(String bill, String time, String method);

  /// No description provided for @kioskTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get kioskTotal;

  /// No description provided for @kioskPaidMethod.
  ///
  /// In en, this message translates to:
  /// **'Paid ({method})'**
  String kioskPaidMethod(String method);

  /// No description provided for @kioskChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get kioskChange;

  /// No description provided for @kioskPrintReceipt.
  ///
  /// In en, this message translates to:
  /// **'Print receipt'**
  String get kioskPrintReceipt;

  /// No description provided for @kioskPrintedMessage.
  ///
  /// In en, this message translates to:
  /// **'Sent receipt to system print dialog.'**
  String get kioskPrintedMessage;

  /// No description provided for @kioskNewSale.
  ///
  /// In en, this message translates to:
  /// **'New sale'**
  String get kioskNewSale;

  /// No description provided for @kioskSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Kiosk settings'**
  String get kioskSettingsTitle;

  /// No description provided for @kioskIdleTimeoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Idle PIN lock timeout'**
  String get kioskIdleTimeoutTitle;

  /// No description provided for @kioskMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String kioskMinutes(int minutes);

  /// No description provided for @kioskServerConnection.
  ///
  /// In en, this message translates to:
  /// **'Server connection'**
  String get kioskServerConnection;

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get navProducts;

  /// No description provided for @navCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get navCategories;

  /// No description provided for @navInventory.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get navInventory;

  /// No description provided for @navSales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get navSales;

  /// No description provided for @navReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get navReports;

  /// No description provided for @navUsers.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get navUsers;

  /// No description provided for @navAuditLog.
  ///
  /// In en, this message translates to:
  /// **'Audit log'**
  String get navAuditLog;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @webGlobalSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search products, SKUs, barcodes'**
  String get webGlobalSearchHint;

  /// No description provided for @webDashboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sales and stock at a glance'**
  String get webDashboardSubtitle;

  /// No description provided for @webTodaysSales.
  ///
  /// In en, this message translates to:
  /// **'Today\'s sales'**
  String get webTodaysSales;

  /// No description provided for @webSalesRangeDays.
  ///
  /// In en, this message translates to:
  /// **'Sales ({days} days)'**
  String webSalesRangeDays(int days);

  /// No description provided for @webItemsSold.
  ///
  /// In en, this message translates to:
  /// **'Items sold'**
  String get webItemsSold;

  /// No description provided for @webAcrossBills.
  ///
  /// In en, this message translates to:
  /// **'Across {bills}'**
  String webAcrossBills(String bills);

  /// No description provided for @webSalesTotal.
  ///
  /// In en, this message translates to:
  /// **'Sales total'**
  String get webSalesTotal;

  /// No description provided for @webCompletedBills.
  ///
  /// In en, this message translates to:
  /// **'Completed bills'**
  String get webCompletedBills;

  /// No description provided for @webLowStockItems.
  ///
  /// In en, this message translates to:
  /// **'Low-stock items'**
  String get webLowStockItems;

  /// No description provided for @webReorderSoon.
  ///
  /// In en, this message translates to:
  /// **'Reorder soon'**
  String get webReorderSoon;

  /// No description provided for @webSalesThisWeek.
  ///
  /// In en, this message translates to:
  /// **'Sales this week'**
  String get webSalesThisWeek;

  /// No description provided for @webDailyRevenue7Days.
  ///
  /// In en, this message translates to:
  /// **'Daily revenue, last 7 days'**
  String get webDailyRevenue7Days;

  /// No description provided for @webTopProducts.
  ///
  /// In en, this message translates to:
  /// **'Top products'**
  String get webTopProducts;

  /// No description provided for @webRevenueThisWeek.
  ///
  /// In en, this message translates to:
  /// **'Revenue this week'**
  String get webRevenueThisWeek;

  /// No description provided for @webLowStockTitle.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get webLowStockTitle;

  /// No description provided for @webLowStockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Items at or below their threshold'**
  String get webLowStockSubtitle;

  /// No description provided for @webAllStocked.
  ///
  /// In en, this message translates to:
  /// **'All items sufficiently stocked'**
  String get webAllStocked;

  /// No description provided for @webRecentSales.
  ///
  /// In en, this message translates to:
  /// **'Recent sales'**
  String get webRecentSales;

  /// No description provided for @webLatestBills.
  ///
  /// In en, this message translates to:
  /// **'Latest bills'**
  String get webLatestBills;

  /// No description provided for @webNoSalesYet.
  ///
  /// In en, this message translates to:
  /// **'No sales recorded yet'**
  String get webNoSalesYet;

  /// No description provided for @webCsvPrepared.
  ///
  /// In en, this message translates to:
  /// **'Prepared CSV ({rows} rows).'**
  String webCsvPrepared(int rows);

  /// No description provided for @webCsvExported.
  ///
  /// In en, this message translates to:
  /// **'Exported CSV ({rows} bills).'**
  String webCsvExported(int rows);

  /// No description provided for @webMyShift.
  ///
  /// In en, this message translates to:
  /// **'My shift'**
  String get webMyShift;

  /// No description provided for @webMySalesToday.
  ///
  /// In en, this message translates to:
  /// **'My sales today'**
  String get webMySalesToday;

  /// No description provided for @webAverageBill.
  ///
  /// In en, this message translates to:
  /// **'Average bill'**
  String get webAverageBill;

  /// No description provided for @webYourAverage.
  ///
  /// In en, this message translates to:
  /// **'Your average'**
  String get webYourAverage;

  /// No description provided for @webCashSales.
  ///
  /// In en, this message translates to:
  /// **'Cash sales'**
  String get webCashSales;

  /// No description provided for @webCashPaymentsOnly.
  ///
  /// In en, this message translates to:
  /// **'Cash payments only'**
  String get webCashPaymentsOnly;

  /// No description provided for @webMyBills.
  ///
  /// In en, this message translates to:
  /// **'My bills'**
  String get webMyBills;

  /// No description provided for @webNoBillsYet.
  ///
  /// In en, this message translates to:
  /// **'No bills completed yet'**
  String get webNoBillsYet;

  /// No description provided for @webCashierReadOnlyNote.
  ///
  /// In en, this message translates to:
  /// **'Products are read-only for cashiers. Ask the stock keeper or owner to change prices or stock.'**
  String get webCashierReadOnlyNote;

  /// No description provided for @webActiveProductsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} active products'**
  String webActiveProductsCount(int count);

  /// No description provided for @webAddProduct.
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get webAddProduct;

  /// No description provided for @webEditProduct.
  ///
  /// In en, this message translates to:
  /// **'Edit product'**
  String get webEditProduct;

  /// No description provided for @webEditThreshold.
  ///
  /// In en, this message translates to:
  /// **'Edit threshold'**
  String get webEditThreshold;

  /// No description provided for @webSaveProduct.
  ///
  /// In en, this message translates to:
  /// **'Save product'**
  String get webSaveProduct;

  /// No description provided for @webProductName.
  ///
  /// In en, this message translates to:
  /// **'Product name'**
  String get webProductName;

  /// No description provided for @webBarcode.
  ///
  /// In en, this message translates to:
  /// **'Barcode'**
  String get webBarcode;

  /// No description provided for @webSku.
  ///
  /// In en, this message translates to:
  /// **'SKU'**
  String get webSku;

  /// No description provided for @webCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get webCategory;

  /// No description provided for @webCostPriceInr.
  ///
  /// In en, this message translates to:
  /// **'Cost price (₹)'**
  String get webCostPriceInr;

  /// No description provided for @webSellPriceInr.
  ///
  /// In en, this message translates to:
  /// **'Sell price (₹)'**
  String get webSellPriceInr;

  /// No description provided for @webTaxRatePercent.
  ///
  /// In en, this message translates to:
  /// **'Tax rate (%)'**
  String get webTaxRatePercent;

  /// No description provided for @webOpeningStock.
  ///
  /// In en, this message translates to:
  /// **'Opening stock'**
  String get webOpeningStock;

  /// No description provided for @webLowStockThreshold.
  ///
  /// In en, this message translates to:
  /// **'Low-stock threshold'**
  String get webLowStockThreshold;

  /// No description provided for @webDescriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get webDescriptionOptional;

  /// No description provided for @webSearchProductsHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name, SKU or barcode'**
  String get webSearchProductsHint;

  /// No description provided for @webAllProducts.
  ///
  /// In en, this message translates to:
  /// **'All products'**
  String get webAllProducts;

  /// No description provided for @webNoMatchingProducts.
  ///
  /// In en, this message translates to:
  /// **'No matching products'**
  String get webNoMatchingProducts;

  /// No description provided for @webColProduct.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get webColProduct;

  /// No description provided for @webColCost.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get webColCost;

  /// No description provided for @webColPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get webColPrice;

  /// No description provided for @webColStock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get webColStock;

  /// No description provided for @webColStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get webColStatus;

  /// No description provided for @webColActions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get webColActions;

  /// No description provided for @webDeactivateProductTitle.
  ///
  /// In en, this message translates to:
  /// **'Deactivate product?'**
  String get webDeactivateProductTitle;

  /// No description provided for @webDeactivateProductMessage.
  ///
  /// In en, this message translates to:
  /// **'Deactivate {name}?'**
  String webDeactivateProductMessage(String name);

  /// No description provided for @webDeactivate.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get webDeactivate;

  /// No description provided for @webStock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get webStock;

  /// No description provided for @webInventorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Stock on hand, thresholds and movements'**
  String get webInventorySubtitle;

  /// No description provided for @webStockValue.
  ///
  /// In en, this message translates to:
  /// **'Stock value'**
  String get webStockValue;

  /// No description provided for @webAcrossProductsCount.
  ///
  /// In en, this message translates to:
  /// **'Across {count} products'**
  String webAcrossProductsCount(int count);

  /// No description provided for @webNeedsReorder.
  ///
  /// In en, this message translates to:
  /// **'Needs reorder'**
  String get webNeedsReorder;

  /// No description provided for @webAtOrBelowThreshold.
  ///
  /// In en, this message translates to:
  /// **'At or below threshold'**
  String get webAtOrBelowThreshold;

  /// No description provided for @webTotalUnits.
  ///
  /// In en, this message translates to:
  /// **'Total units'**
  String get webTotalUnits;

  /// No description provided for @webAcrossAllItems.
  ///
  /// In en, this message translates to:
  /// **'Across all items'**
  String get webAcrossAllItems;

  /// No description provided for @webStockLevels.
  ///
  /// In en, this message translates to:
  /// **'Stock levels'**
  String get webStockLevels;

  /// No description provided for @webAdjustStockTitle.
  ///
  /// In en, this message translates to:
  /// **'Adjust stock · {name}'**
  String webAdjustStockTitle(String name);

  /// No description provided for @webMovementType.
  ///
  /// In en, this message translates to:
  /// **'Movement type'**
  String get webMovementType;

  /// No description provided for @webNewStockCount.
  ///
  /// In en, this message translates to:
  /// **'New stock count'**
  String get webNewStockCount;

  /// No description provided for @webQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get webQuantity;

  /// No description provided for @webReasonOrNote.
  ///
  /// In en, this message translates to:
  /// **'Reason / note'**
  String get webReasonOrNote;

  /// No description provided for @webReasonOrNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Supplier delivery or stock count'**
  String get webReasonOrNoteHint;

  /// No description provided for @webSalesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Every bill from the kiosk and portal'**
  String get webSalesSubtitle;

  /// No description provided for @webAllDates.
  ///
  /// In en, this message translates to:
  /// **'All dates'**
  String get webAllDates;

  /// No description provided for @webAllPayments.
  ///
  /// In en, this message translates to:
  /// **'All payments'**
  String get webAllPayments;

  /// No description provided for @webAllCashiers.
  ///
  /// In en, this message translates to:
  /// **'All cashiers'**
  String get webAllCashiers;

  /// No description provided for @webTotalSales.
  ///
  /// In en, this message translates to:
  /// **'Total sales'**
  String get webTotalSales;

  /// No description provided for @webFromBills.
  ///
  /// In en, this message translates to:
  /// **'From {bills}'**
  String webFromBills(String bills);

  /// No description provided for @webCashShare.
  ///
  /// In en, this message translates to:
  /// **'Cash share'**
  String get webCashShare;

  /// No description provided for @webCashShareDetail.
  ///
  /// In en, this message translates to:
  /// **'Cash: {amount}'**
  String webCashShareDetail(String amount);

  /// No description provided for @webVoidedRefunds.
  ///
  /// In en, this message translates to:
  /// **'Voided / refunds'**
  String get webVoidedRefunds;

  /// No description provided for @webExcludedFromTotals.
  ///
  /// In en, this message translates to:
  /// **'Excluded from totals'**
  String get webExcludedFromTotals;

  /// No description provided for @webBills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get webBills;

  /// No description provided for @webBillsHint.
  ///
  /// In en, this message translates to:
  /// **'Click a bill to see its items and payment'**
  String get webBillsHint;

  /// No description provided for @webNoBillsMatch.
  ///
  /// In en, this message translates to:
  /// **'No bills match your filters'**
  String get webNoBillsMatch;

  /// No description provided for @webColBill.
  ///
  /// In en, this message translates to:
  /// **'Bill'**
  String get webColBill;

  /// No description provided for @webColCashier.
  ///
  /// In en, this message translates to:
  /// **'Cashier'**
  String get webColCashier;

  /// No description provided for @webColItems.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get webColItems;

  /// No description provided for @webColPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get webColPayment;

  /// No description provided for @webColTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get webColTotal;

  /// No description provided for @webBillDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Bill {bill} · {method}'**
  String webBillDialogTitle(String bill, String method);

  /// No description provided for @webBillDialogSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Cashier: {cashier} · Status: {status}'**
  String webBillDialogSubtitle(String cashier, String status);

  /// No description provided for @webReportsSubtitleStock.
  ///
  /// In en, this message translates to:
  /// **'Stock valuation and unit counts'**
  String get webReportsSubtitleStock;

  /// No description provided for @webReportsSubtitleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Sales, profit and stock reports'**
  String get webReportsSubtitleAdmin;

  /// No description provided for @webTabSales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get webTabSales;

  /// No description provided for @webTabProfit.
  ///
  /// In en, this message translates to:
  /// **'Profit'**
  String get webTabProfit;

  /// No description provided for @webTabProductPerformance.
  ///
  /// In en, this message translates to:
  /// **'Product performance'**
  String get webTabProductPerformance;

  /// No description provided for @webTabStockValuation.
  ///
  /// In en, this message translates to:
  /// **'Stock valuation'**
  String get webTabStockValuation;

  /// No description provided for @webRevenue30Days.
  ///
  /// In en, this message translates to:
  /// **'Revenue, 30 days'**
  String get webRevenue30Days;

  /// No description provided for @webActiveDaysCount.
  ///
  /// In en, this message translates to:
  /// **'{count} active days'**
  String webActiveDaysCount(int count);

  /// No description provided for @webCashSalesOnly.
  ///
  /// In en, this message translates to:
  /// **'Cash sales only'**
  String get webCashSalesOnly;

  /// No description provided for @webExcludesOtherMethods.
  ///
  /// In en, this message translates to:
  /// **'Excludes Card, UPI & Other'**
  String get webExcludesOtherMethods;

  /// No description provided for @webUnitsSold.
  ///
  /// In en, this message translates to:
  /// **'Units sold'**
  String get webUnitsSold;

  /// No description provided for @webDailySales.
  ///
  /// In en, this message translates to:
  /// **'Daily sales'**
  String get webDailySales;

  /// No description provided for @webLast14Days.
  ///
  /// In en, this message translates to:
  /// **'Last 14 days'**
  String get webLast14Days;

  /// No description provided for @webSalesByPaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Sales by payment method'**
  String get webSalesByPaymentMethod;

  /// No description provided for @webColPaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get webColPaymentMethod;

  /// No description provided for @webColBills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get webColBills;

  /// No description provided for @webNoProductSalesYet.
  ///
  /// In en, this message translates to:
  /// **'No product sales yet'**
  String get webNoProductSalesYet;

  /// No description provided for @webColUnitsSold.
  ///
  /// In en, this message translates to:
  /// **'Units sold'**
  String get webColUnitsSold;

  /// No description provided for @webColRevenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get webColRevenue;

  /// No description provided for @webNoStockValuation.
  ///
  /// In en, this message translates to:
  /// **'No stock valuation available'**
  String get webNoStockValuation;

  /// No description provided for @webColCostValue.
  ///
  /// In en, this message translates to:
  /// **'Cost value'**
  String get webColCostValue;

  /// No description provided for @webColRetailValue.
  ///
  /// In en, this message translates to:
  /// **'Retail value'**
  String get webColRetailValue;

  /// No description provided for @webUsersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Who can sign in and what they can do'**
  String get webUsersSubtitle;

  /// No description provided for @webAddUser.
  ///
  /// In en, this message translates to:
  /// **'Add user'**
  String get webAddUser;

  /// No description provided for @webAllUsers.
  ///
  /// In en, this message translates to:
  /// **'All users'**
  String get webAllUsers;

  /// No description provided for @webColUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get webColUser;

  /// No description provided for @webColRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get webColRole;

  /// No description provided for @webDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get webDisplayName;

  /// No description provided for @webKioskPinOptional.
  ///
  /// In en, this message translates to:
  /// **'Kiosk PIN (optional)'**
  String get webKioskPinOptional;

  /// No description provided for @webCreateUser.
  ///
  /// In en, this message translates to:
  /// **'Create user'**
  String get webCreateUser;

  /// No description provided for @webChangeRoleTitle.
  ///
  /// In en, this message translates to:
  /// **'Change role · {name}'**
  String webChangeRoleTitle(String name);

  /// No description provided for @webDeactivateUserTitle.
  ///
  /// In en, this message translates to:
  /// **'Deactivate user?'**
  String get webDeactivateUserTitle;

  /// No description provided for @webRoles.
  ///
  /// In en, this message translates to:
  /// **'Roles'**
  String get webRoles;

  /// No description provided for @webRolesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What each role can do'**
  String get webRolesSubtitle;

  /// No description provided for @webRoleDescAdmin.
  ///
  /// In en, this message translates to:
  /// **'Everything, including users, prices and reports'**
  String get webRoleDescAdmin;

  /// No description provided for @webRoleDescCashier.
  ///
  /// In en, this message translates to:
  /// **'Sell, scan, take payment and print receipts'**
  String get webRoleDescCashier;

  /// No description provided for @webRoleDescStockKeeper.
  ///
  /// In en, this message translates to:
  /// **'Stock in, stock adjustments and low-stock alerts'**
  String get webRoleDescStockKeeper;

  /// No description provided for @webCategoriesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Group products so they are easy to find'**
  String get webCategoriesSubtitle;

  /// No description provided for @webAddCategory.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get webAddCategory;

  /// No description provided for @webRenameCategory.
  ///
  /// In en, this message translates to:
  /// **'Rename category'**
  String get webRenameCategory;

  /// No description provided for @webCategoryName.
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get webCategoryName;

  /// No description provided for @webAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get webAllCategories;

  /// No description provided for @webCategoriesDeleteRule.
  ///
  /// In en, this message translates to:
  /// **'A category with products cannot be deleted until those products move'**
  String get webCategoriesDeleteRule;

  /// No description provided for @webColProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get webColProducts;

  /// No description provided for @webMoveProductsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Move products before deleting'**
  String get webMoveProductsTooltip;

  /// No description provided for @webDeleteCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete category?'**
  String get webDeleteCategoryTitle;

  /// No description provided for @webDeleteCategoryMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String webDeleteCategoryMessage(String name);

  /// No description provided for @webSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shop details, receipts and defaults'**
  String get webSettingsSubtitle;

  /// No description provided for @webSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get webSaveChanges;

  /// No description provided for @webSavingChanges.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get webSavingChanges;

  /// No description provided for @webSettingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Settings saved.'**
  String get webSettingsSaved;

  /// No description provided for @webCouldNotSaveSettings.
  ///
  /// In en, this message translates to:
  /// **'Could not save settings: {error}'**
  String webCouldNotSaveSettings(String error);

  /// No description provided for @webShopProfile.
  ///
  /// In en, this message translates to:
  /// **'Shop profile'**
  String get webShopProfile;

  /// No description provided for @webShopName.
  ///
  /// In en, this message translates to:
  /// **'Shop name'**
  String get webShopName;

  /// No description provided for @webAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get webAddress;

  /// No description provided for @webAddressHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the shop address'**
  String get webAddressHint;

  /// No description provided for @webCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get webCurrency;

  /// No description provided for @webCurrencyValue.
  ///
  /// In en, this message translates to:
  /// **'₹ Indian rupee ({code})'**
  String webCurrencyValue(String code);

  /// No description provided for @webReceipts.
  ///
  /// In en, this message translates to:
  /// **'Receipts'**
  String get webReceipts;

  /// No description provided for @webReceiptFooter.
  ///
  /// In en, this message translates to:
  /// **'Receipt footer'**
  String get webReceiptFooter;

  /// No description provided for @webInventoryKioskDefaults.
  ///
  /// In en, this message translates to:
  /// **'Inventory & kiosk defaults'**
  String get webInventoryKioskDefaults;

  /// No description provided for @webKioskIdleLockMinutes.
  ///
  /// In en, this message translates to:
  /// **'Kiosk idle lock (minutes)'**
  String get webKioskIdleLockMinutes;

  /// No description provided for @webDevices.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get webDevices;

  /// No description provided for @webCounter1Kiosk.
  ///
  /// In en, this message translates to:
  /// **'Counter 1 kiosk'**
  String get webCounter1Kiosk;

  /// No description provided for @webCounter1KioskDetail.
  ///
  /// In en, this message translates to:
  /// **'Windows · last seen now'**
  String get webCounter1KioskDetail;

  /// No description provided for @webUsbScanner.
  ///
  /// In en, this message translates to:
  /// **'USB barcode scanner'**
  String get webUsbScanner;

  /// No description provided for @webUsbScannerDetail.
  ///
  /// In en, this message translates to:
  /// **'Works as a keyboard · no setup'**
  String get webUsbScannerDetail;

  /// No description provided for @webAuditSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Every price, stock and voided-sale change, with who made it'**
  String get webAuditSubtitle;

  /// No description provided for @webFilterPrices.
  ///
  /// In en, this message translates to:
  /// **'Prices'**
  String get webFilterPrices;

  /// No description provided for @webFilterStock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get webFilterStock;

  /// No description provided for @webFilterVoidedSales.
  ///
  /// In en, this message translates to:
  /// **'Voided sales'**
  String get webFilterVoidedSales;

  /// No description provided for @webFilterUsers.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get webFilterUsers;

  /// No description provided for @webActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get webActivity;

  /// No description provided for @webNoAuditEvents.
  ///
  /// In en, this message translates to:
  /// **'No audit events'**
  String get webNoAuditEvents;

  /// No description provided for @webColTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get webColTime;

  /// No description provided for @webColAction.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get webColAction;

  /// No description provided for @webColDetail.
  ///
  /// In en, this message translates to:
  /// **'Detail'**
  String get webColDetail;

  /// No description provided for @mobilePriceCheck.
  ///
  /// In en, this message translates to:
  /// **'Price check'**
  String get mobilePriceCheck;

  /// No description provided for @mobileCounterStock.
  ///
  /// In en, this message translates to:
  /// **'Counter stock'**
  String get mobileCounterStock;

  /// No description provided for @mobileScanBarcode.
  ///
  /// In en, this message translates to:
  /// **'Scan barcode'**
  String get mobileScanBarcode;

  /// No description provided for @mobileSearchProducts.
  ///
  /// In en, this message translates to:
  /// **'Search products'**
  String get mobileSearchProducts;

  /// No description provided for @mobileScannedToday.
  ///
  /// In en, this message translates to:
  /// **'Scanned today'**
  String get mobileScannedToday;

  /// No description provided for @mobileRecentlyScanned.
  ///
  /// In en, this message translates to:
  /// **'Recently scanned'**
  String get mobileRecentlyScanned;

  /// No description provided for @mobileNoCachedProducts.
  ///
  /// In en, this message translates to:
  /// **'No products cached yet'**
  String get mobileNoCachedProducts;

  /// No description provided for @mobileNoCachedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Scan a barcode or pull to refresh.'**
  String get mobileNoCachedSubtitle;

  /// No description provided for @mobilePointCamera.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at a barcode'**
  String get mobilePointCamera;

  /// No description provided for @mobileTorchOn.
  ///
  /// In en, this message translates to:
  /// **'Torch on'**
  String get mobileTorchOn;

  /// No description provided for @mobileTorchOff.
  ///
  /// In en, this message translates to:
  /// **'Torch off'**
  String get mobileTorchOff;

  /// No description provided for @mobileEnterSku.
  ///
  /// In en, this message translates to:
  /// **'Enter SKU'**
  String get mobileEnterSku;

  /// No description provided for @mobileEnterSkuTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter SKU or barcode'**
  String get mobileEnterSkuTitle;

  /// No description provided for @mobileEnterSkuHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 884021'**
  String get mobileEnterSkuHint;

  /// No description provided for @mobileLookUp.
  ///
  /// In en, this message translates to:
  /// **'Look up'**
  String get mobileLookUp;

  /// No description provided for @mobileNotFound.
  ///
  /// In en, this message translates to:
  /// **'Not found'**
  String get mobileNotFound;

  /// No description provided for @mobileNotFoundDetail.
  ///
  /// In en, this message translates to:
  /// **'No product matched \"{code}\".'**
  String mobileNotFoundDetail(String code);

  /// No description provided for @mobileSearchBySkuOrName.
  ///
  /// In en, this message translates to:
  /// **'Search by SKU or name'**
  String get mobileSearchBySkuOrName;

  /// No description provided for @mobileLastScan.
  ///
  /// In en, this message translates to:
  /// **'Last scan'**
  String get mobileLastScan;

  /// No description provided for @mobileProductTitle.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get mobileProductTitle;

  /// No description provided for @mobileCostLabel.
  ///
  /// In en, this message translates to:
  /// **'Cost {amount}'**
  String mobileCostLabel(String amount);

  /// No description provided for @mobileOnHand.
  ///
  /// In en, this message translates to:
  /// **'On hand'**
  String get mobileOnHand;

  /// No description provided for @mobileThresholdLabel.
  ///
  /// In en, this message translates to:
  /// **'Low-stock threshold {count}'**
  String mobileThresholdLabel(int count);

  /// No description provided for @mobileRecentMovements.
  ///
  /// In en, this message translates to:
  /// **'Recent movements'**
  String get mobileRecentMovements;

  /// No description provided for @mobileNoRecentMovements.
  ///
  /// In en, this message translates to:
  /// **'No recent movements'**
  String get mobileNoRecentMovements;

  /// No description provided for @mobileBalanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Bal {count}'**
  String mobileBalanceLabel(int count);

  /// No description provided for @mobileStockInTitle.
  ///
  /// In en, this message translates to:
  /// **'Stock in'**
  String get mobileStockInTitle;

  /// No description provided for @mobileInStockNow.
  ///
  /// In en, this message translates to:
  /// **'{count} in stock now'**
  String mobileInStockNow(int count);

  /// No description provided for @mobileNoteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get mobileNoteOptional;

  /// No description provided for @mobileAddNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Add a note'**
  String get mobileAddNoteHint;

  /// No description provided for @mobileStockInSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved! New stock count: {count}'**
  String mobileStockInSaved(int count);

  /// No description provided for @mobileSaveStockIn.
  ///
  /// In en, this message translates to:
  /// **'Save stock in'**
  String get mobileSaveStockIn;

  /// No description provided for @mobileLowStockThresholdCount.
  ///
  /// In en, this message translates to:
  /// **'{count} left · threshold {threshold}'**
  String mobileLowStockThresholdCount(int count, int threshold);

  /// No description provided for @mobileLowStockCountSummary.
  ///
  /// In en, this message translates to:
  /// **'{count} items at or below their threshold'**
  String mobileLowStockCountSummary(int count);

  /// No description provided for @mobileFilterLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get mobileFilterLow;

  /// No description provided for @mobileFilterOut.
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get mobileFilterOut;

  /// No description provided for @mobileServer.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get mobileServer;

  /// No description provided for @mobileServerAddress.
  ///
  /// In en, this message translates to:
  /// **'Server address'**
  String get mobileServerAddress;

  /// No description provided for @mobileChangeServer.
  ///
  /// In en, this message translates to:
  /// **'Change server'**
  String get mobileChangeServer;

  /// No description provided for @mobileServerDisplay.
  ///
  /// In en, this message translates to:
  /// **'Server: {url}'**
  String mobileServerDisplay(String url);

  /// No description provided for @mobileScanner.
  ///
  /// In en, this message translates to:
  /// **'Scanner'**
  String get mobileScanner;

  /// No description provided for @mobilePhoneCamera.
  ///
  /// In en, this message translates to:
  /// **'Phone camera'**
  String get mobilePhoneCamera;

  /// No description provided for @mobileDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get mobileDefault;

  /// No description provided for @mobileBluetoothScanner.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth scanner'**
  String get mobileBluetoothScanner;

  /// No description provided for @mobileNotPaired.
  ///
  /// In en, this message translates to:
  /// **'Not paired'**
  String get mobileNotPaired;

  /// No description provided for @mobileDefaultThresholdUnits.
  ///
  /// In en, this message translates to:
  /// **'{count} units'**
  String mobileDefaultThresholdUnits(int count);

  /// No description provided for @mobileAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get mobileAccount;

  /// No description provided for @mobileSignedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {name}'**
  String mobileSignedInAs(String name);

  /// No description provided for @mobileRoleLabel.
  ///
  /// In en, this message translates to:
  /// **'Role: {role}'**
  String mobileRoleLabel(String role);

  /// No description provided for @mobileVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String mobileVersion(String version);

  /// No description provided for @mobileNoConnection.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get mobileNoConnection;

  /// No description provided for @mobileOfflineSyncDetail.
  ///
  /// In en, this message translates to:
  /// **'Showing stock from {time}. Changes will sync when you are back online.'**
  String mobileOfflineSyncDetail(String time);

  /// No description provided for @mobileOfflineEarlier.
  ///
  /// In en, this message translates to:
  /// **'earlier'**
  String get mobileOfflineEarlier;

  /// No description provided for @mobileOfflineStockBlocked.
  ///
  /// In en, this message translates to:
  /// **'No connection. Stock changes need to be saved when you are back online.'**
  String get mobileOfflineStockBlocked;

  /// No description provided for @errNetwork.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the server. Check your connection and try again.'**
  String get errNetwork;

  /// No description provided for @errUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Your session expired. Please sign in again.'**
  String get errUnauthorized;

  /// No description provided for @errForbidden.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to perform this action.'**
  String get errForbidden;

  /// No description provided for @errInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid username, password, or PIN.'**
  String get errInvalidCredentials;

  /// No description provided for @errRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many failed login attempts. Please wait 15 minutes and try again.'**
  String get errRateLimited;

  /// No description provided for @errStockInsufficient.
  ///
  /// In en, this message translates to:
  /// **'Not enough stock available for this change.'**
  String get errStockInsufficient;

  /// No description provided for @errSaleUnderpayment.
  ///
  /// In en, this message translates to:
  /// **'Amount tendered is less than the total due.'**
  String get errSaleUnderpayment;

  /// No description provided for @errDuplicateSku.
  ///
  /// In en, this message translates to:
  /// **'A product with this SKU already exists.'**
  String get errDuplicateSku;

  /// No description provided for @errDuplicateBarcode.
  ///
  /// In en, this message translates to:
  /// **'A product with this barcode already exists.'**
  String get errDuplicateBarcode;

  /// No description provided for @errCategoryNotEmpty.
  ///
  /// In en, this message translates to:
  /// **'Move or remove products in this category before deleting it.'**
  String get errCategoryNotEmpty;

  /// No description provided for @errDuplicateUsername.
  ///
  /// In en, this message translates to:
  /// **'This username is already taken.'**
  String get errDuplicateUsername;

  /// No description provided for @errCannotDeactivateSelf.
  ///
  /// In en, this message translates to:
  /// **'You cannot deactivate your own account.'**
  String get errCannotDeactivateSelf;

  /// No description provided for @errProductNotFound.
  ///
  /// In en, this message translates to:
  /// **'Product not found.'**
  String get errProductNotFound;

  /// No description provided for @errCategoryNotFound.
  ///
  /// In en, this message translates to:
  /// **'Category not found.'**
  String get errCategoryNotFound;

  /// No description provided for @errCategoryDuplicate.
  ///
  /// In en, this message translates to:
  /// **'A category with this name already exists.'**
  String get errCategoryDuplicate;

  /// No description provided for @errCategoryNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Category name is required.'**
  String get errCategoryNameRequired;

  /// No description provided for @errProductRequiredFields.
  ///
  /// In en, this message translates to:
  /// **'Product name and SKU are required.'**
  String get errProductRequiredFields;

  /// No description provided for @errProductNegativeValues.
  ///
  /// In en, this message translates to:
  /// **'Prices and stock quantities cannot be negative.'**
  String get errProductNegativeValues;

  /// No description provided for @errStockNegativeQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity cannot be negative.'**
  String get errStockNegativeQuantity;

  /// No description provided for @errStockZeroQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity must be greater than zero.'**
  String get errStockZeroQuantity;

  /// No description provided for @errSaleLinesRequired.
  ///
  /// In en, this message translates to:
  /// **'Add at least one item to the sale.'**
  String get errSaleLinesRequired;

  /// No description provided for @errSaleProductInactive.
  ///
  /// In en, this message translates to:
  /// **'One or more selected products are inactive.'**
  String get errSaleProductInactive;

  /// No description provided for @errSaleVoidReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a reason to void this sale.'**
  String get errSaleVoidReasonRequired;

  /// No description provided for @errSaleAlreadyVoided.
  ///
  /// In en, this message translates to:
  /// **'This sale has already been voided.'**
  String get errSaleAlreadyVoided;

  /// No description provided for @errSettingsRequired.
  ///
  /// In en, this message translates to:
  /// **'Shop name and currency code are required.'**
  String get errSettingsRequired;

  /// No description provided for @errSettingsInvalid.
  ///
  /// In en, this message translates to:
  /// **'Tax rate, threshold, and idle lock minutes must be valid.'**
  String get errSettingsInvalid;

  /// No description provided for @errUserFieldsRequired.
  ///
  /// In en, this message translates to:
  /// **'Username, display name, and password are required.'**
  String get errUserFieldsRequired;

  /// No description provided for @errUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errUnknown;

  /// No description provided for @timeJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get timeJustNow;

  /// No description provided for @timeMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min ago'**
  String timeMinutesAgo(int minutes);

  /// No description provided for @timeHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{hours} hr ago'**
  String timeHoursAgo(int hours);

  /// No description provided for @webSalesTrend30Days.
  ///
  /// In en, this message translates to:
  /// **'30-day sales trend'**
  String get webSalesTrend30Days;

  /// No description provided for @webDailyRevenue30Days.
  ///
  /// In en, this message translates to:
  /// **'Daily revenue, last 30 days'**
  String get webDailyRevenue30Days;

  /// No description provided for @webStockHealth.
  ///
  /// In en, this message translates to:
  /// **'Stock health'**
  String get webStockHealth;

  /// No description provided for @webOverallCatalog.
  ///
  /// In en, this message translates to:
  /// **'Overall catalog status'**
  String get webOverallCatalog;

  /// No description provided for @webPaymentMix.
  ///
  /// In en, this message translates to:
  /// **'Payment mix'**
  String get webPaymentMix;

  /// No description provided for @webLast30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get webLast30Days;

  /// No description provided for @webTopProductsChart.
  ///
  /// In en, this message translates to:
  /// **'Top products by revenue'**
  String get webTopProductsChart;

  /// No description provided for @webStockByCategory.
  ///
  /// In en, this message translates to:
  /// **'Stock value by category'**
  String get webStockByCategory;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'kn'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'kn':
      return AppLocalizationsKn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
