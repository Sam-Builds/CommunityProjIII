// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Shop POS';

  @override
  String get languageSwitchLabel => 'English / ಕನ್ನಡ';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageKannada => 'ಕನ್ನಡ';

  @override
  String get commonSave => 'Save';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonRetrying => 'Retrying...';

  @override
  String get commonBack => 'Back';

  @override
  String get commonClose => 'Close';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonClear => 'Clear';

  @override
  String get commonSignIn => 'Sign in';

  @override
  String get commonSigningIn => 'Signing in...';

  @override
  String get commonSignOut => 'Sign out';

  @override
  String get commonSaving => 'Saving...';

  @override
  String get commonExportCsv => 'Export CSV';

  @override
  String get commonAll => 'All';

  @override
  String get commonSearch => 'Search';

  @override
  String get commonHome => 'Home';

  @override
  String get commonScan => 'Scan';

  @override
  String get commonSettings => 'Settings';

  @override
  String get commonActive => 'Active';

  @override
  String get commonInactive => 'Inactive';

  @override
  String get commonConnected => 'Connected';

  @override
  String get commonOffline => 'Offline';

  @override
  String get commonToday => 'Today';

  @override
  String get commonYesterday => 'Yesterday';

  @override
  String commonDaysCount(int days) {
    return '$days days';
  }

  @override
  String commonItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
      zero: '0 items',
    );
    return '$_temp0';
  }

  @override
  String commonBillCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bills',
      one: '1 bill',
      zero: '0 bills',
    );
    return '$_temp0';
  }

  @override
  String commonInStockCount(int count) {
    return '$count in stock';
  }

  @override
  String commonLeftCount(int count) {
    return '$count left';
  }

  @override
  String commonMinThreshold(int count) {
    return 'Min $count';
  }

  @override
  String get statusInStock => 'In stock';

  @override
  String get statusLowStock => 'Low stock';

  @override
  String get statusOutOfStock => 'Out of stock';

  @override
  String get paymentCash => 'Cash';

  @override
  String get paymentCard => 'Card';

  @override
  String get paymentUpi => 'UPI';

  @override
  String get paymentOther => 'Other';

  @override
  String get saleStatusCompleted => 'Completed';

  @override
  String get saleStatusRefunded => 'Refunded';

  @override
  String get saleStatusVoided => 'Voided';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get roleCashier => 'Cashier';

  @override
  String get roleStockKeeper => 'Stock keeper';

  @override
  String get movementIn => 'Stock in';

  @override
  String get movementOut => 'Stock out';

  @override
  String get movementAdjust => 'Adjust';

  @override
  String get reasonOpeningStock => 'Opening stock';

  @override
  String get reasonStockIn => 'Received from supplier';

  @override
  String get reasonSale => 'Sale';

  @override
  String get reasonAdjustment => 'Stock count adjustment';

  @override
  String get reasonVoidReturn => 'Void return';

  @override
  String get reasonRefundReturn => 'Customer return';

  @override
  String get scanFieldHint => 'Scan barcode or type SKU / product name';

  @override
  String get kioskScanFieldHint => 'Scan barcode or type SKU';

  @override
  String get tooltipDecreaseQty => 'Decrease quantity';

  @override
  String get tooltipIncreaseQty => 'Increase quantity';

  @override
  String get tooltipRemoveItem => 'Remove item';

  @override
  String get tooltipEditProduct => 'Edit product';

  @override
  String get tooltipDeactivateProduct => 'Deactivate product';

  @override
  String get tooltipLockScreen => 'Lock screen';

  @override
  String get tooltipLightMode => 'Switch to light mode';

  @override
  String get tooltipDarkMode => 'Switch to dark mode';

  @override
  String get tooltipLowStockAlerts => 'Low stock alerts';

  @override
  String get authUsername => 'Username';

  @override
  String get authEnterUsername => 'Enter username';

  @override
  String get authPassword => 'Password';

  @override
  String get authEnterPassword => 'Enter password';

  @override
  String get authPin => 'PIN';

  @override
  String get authEnterPin => '••••';

  @override
  String get authKeepSignedIn => 'Keep me signed in on this device';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get authForgotPasswordHint =>
      'Ask your store admin to reset your password.';

  @override
  String get authEnterCredentialsError => 'Enter username and password.';

  @override
  String get authEnterPinCredentialsError => 'Enter username and PIN.';

  @override
  String get authCounterSignIn => 'Counter sign-in';

  @override
  String get authConnectedToServer => 'Connected to server';

  @override
  String get authUseDifferentAccount => 'Use a different account';

  @override
  String get authSignInWithPin => 'Sign in with 4-digit PIN';

  @override
  String get authWelcomeBack => 'Welcome back';

  @override
  String get authMobileSubtitle => 'Sign in to check stock and prices';

  @override
  String get authPortalSubtitle =>
      'Inventory, billing and sales for small shops';

  @override
  String get authPortalFooter => 'Sign in to manage stock, prices, and sales.';

  @override
  String get kioskEnterYourPin => 'Enter your PIN';

  @override
  String get kioskIncorrectPin => 'Incorrect PIN. Try again.';

  @override
  String kioskCounterPlatform(String counter, String platform) {
    return '$counter · $platform kiosk';
  }

  @override
  String get kioskHeldButton => 'Held';

  @override
  String kioskHeldButtonCount(int count) {
    return 'Held ($count)';
  }

  @override
  String get kioskShiftOpenBadge => 'Shift open';

  @override
  String get kioskOpenShift => 'Open shift';

  @override
  String get kioskCloseShift => 'Close shift';

  @override
  String get kioskShiftAlreadyOpen => 'Shift already open';

  @override
  String get kioskOpenShiftSubtitle =>
      'Count the cash in the drawer before the first sale.';

  @override
  String get kioskStartingCash => 'Starting cash';

  @override
  String kioskOpenedBy(String name) {
    return 'Opened by $name';
  }

  @override
  String get kioskNoShiftOpen => 'No shift currently open';

  @override
  String get kioskExpectedCash => 'Expected cash';

  @override
  String get kioskCountedCash => 'Counted cash';

  @override
  String get kioskDifference => 'Difference';

  @override
  String get kioskOfflineBanner =>
      'Offline: server unreachable. New sales are blocked until connection is restored.';

  @override
  String get kioskNoShiftBanner =>
      'No shift is open. Open a shift before completing sales.';

  @override
  String kioskNoProductFound(String code) {
    return 'No product found for \"$code\".';
  }

  @override
  String get kioskInsufficientStockTitle => 'Insufficient stock';

  @override
  String kioskInsufficientStockMessage(String name, int count) {
    return '$name only has $count in stock. Add anyway?';
  }

  @override
  String get kioskOverride => 'Override';

  @override
  String get kioskClearSaleTitle => 'Clear sale?';

  @override
  String get kioskClearSaleMessage => 'Remove all items from the current cart?';

  @override
  String get kioskClearSale => 'Clear sale';

  @override
  String get kioskHoldSale => 'Hold sale';

  @override
  String get kioskDiscount => 'Discount';

  @override
  String kioskCartTitle(String items) {
    return 'Cart · $items';
  }

  @override
  String get kioskCartEmptyTitle => 'Cart is empty';

  @override
  String get kioskCartEmptySubtitle =>
      'Scan a barcode or search by name/SKU above.';

  @override
  String get kioskSummary => 'Summary';

  @override
  String get kioskItemsLabel => 'Items';

  @override
  String get kioskSubtotal => 'Subtotal';

  @override
  String get kioskTax => 'Tax';

  @override
  String get kioskTotalDue => 'Total due';

  @override
  String get kioskCheckout => 'Checkout';

  @override
  String get kioskApplyDiscount => 'Apply discount';

  @override
  String get kioskDiscountPercent => 'Percent';

  @override
  String get kioskDiscountAmount => 'Amount';

  @override
  String get kioskDiscountValue => 'Discount value';

  @override
  String get kioskDiscountReason => 'Reason';

  @override
  String get kioskDiscountReasonHint => 'Loyalty customer';

  @override
  String get kioskDiscountReasonRequired => 'Please enter a discount reason.';

  @override
  String get kioskManagerPinNeededTitle => 'Manager PIN needed above 10%';

  @override
  String get kioskManagerPinNeededSubtitle =>
      'Ask a manager to enter their PIN';

  @override
  String get kioskManagerPinHint => 'Manager 4-digit PIN';

  @override
  String get kioskManagerPinRequired =>
      'Manager PIN (4 digits) is required above 10%.';

  @override
  String get kioskIncorrectManagerPin => 'Incorrect manager PIN.';

  @override
  String get kioskVerifying => 'Verifying...';

  @override
  String get kioskHeldSalesTitle => 'Held sales';

  @override
  String get kioskHeldSalesSubtitle =>
      'Resume a held bill on this counter, or discard it';

  @override
  String get kioskNoHeldSales => 'No held sales';

  @override
  String get kioskNoHeldSalesSubtitle =>
      'Use \"Hold sale\" on the main screen to park a bill.';

  @override
  String kioskHeldAt(String time, String items) {
    return 'Held $time · $items';
  }

  @override
  String get kioskResume => 'Resume';

  @override
  String get kioskDiscard => 'Discard';

  @override
  String get kioskSelectHeldBill => 'Select a held bill';

  @override
  String kioskPreview(String items) {
    return 'Preview · $items';
  }

  @override
  String get kioskResumeThisBill => 'Resume this bill';

  @override
  String get kioskPaymentTitle => 'Payment';

  @override
  String get kioskHowPaying => 'How is the customer paying?';

  @override
  String get kioskAmountTendered => 'Amount tendered';

  @override
  String get kioskExact => 'Exact';

  @override
  String get kioskAmountDue => 'Amount due';

  @override
  String get kioskTendered => 'Tendered';

  @override
  String get kioskChangeDue => 'Change due';

  @override
  String get kioskCompleteSale => 'Complete sale';

  @override
  String get kioskCompleting => 'Completing...';

  @override
  String get kioskSaleComplete => 'Sale complete';

  @override
  String kioskBillSummaryLine(String bill, String time, String method) {
    return 'Bill $bill · $time · $method';
  }

  @override
  String get kioskTotal => 'Total';

  @override
  String kioskPaidMethod(String method) {
    return 'Paid ($method)';
  }

  @override
  String get kioskChange => 'Change';

  @override
  String get kioskPrintReceipt => 'Print receipt';

  @override
  String get kioskPrintedMessage => 'Sent receipt to system print dialog.';

  @override
  String get kioskNewSale => 'New sale';

  @override
  String get kioskSettingsTitle => 'Kiosk settings';

  @override
  String get kioskIdleTimeoutTitle => 'Idle PIN lock timeout';

  @override
  String kioskMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get kioskServerConnection => 'Server connection';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navProducts => 'Products';

  @override
  String get navCategories => 'Categories';

  @override
  String get navInventory => 'Inventory';

  @override
  String get navSales => 'Sales';

  @override
  String get navReports => 'Reports';

  @override
  String get navUsers => 'Users';

  @override
  String get navAuditLog => 'Audit log';

  @override
  String get navSettings => 'Settings';

  @override
  String get webGlobalSearchHint => 'Search products, SKUs, barcodes';

  @override
  String get webDashboardSubtitle => 'Sales and stock at a glance';

  @override
  String get webTodaysSales => 'Today\'s sales';

  @override
  String webSalesRangeDays(int days) {
    return 'Sales ($days days)';
  }

  @override
  String get webItemsSold => 'Items sold';

  @override
  String webAcrossBills(String bills) {
    return 'Across $bills';
  }

  @override
  String get webSalesTotal => 'Sales total';

  @override
  String get webCompletedBills => 'Completed bills';

  @override
  String get webLowStockItems => 'Low-stock items';

  @override
  String get webReorderSoon => 'Reorder soon';

  @override
  String get webSalesThisWeek => 'Sales this week';

  @override
  String get webDailyRevenue7Days => 'Daily revenue, last 7 days';

  @override
  String get webTopProducts => 'Top products';

  @override
  String get webRevenueThisWeek => 'Revenue this week';

  @override
  String get webLowStockTitle => 'Low stock';

  @override
  String get webLowStockSubtitle => 'Items at or below their threshold';

  @override
  String get webAllStocked => 'All items sufficiently stocked';

  @override
  String get webRecentSales => 'Recent sales';

  @override
  String get webLatestBills => 'Latest bills';

  @override
  String get webNoSalesYet => 'No sales recorded yet';

  @override
  String webCsvPrepared(int rows) {
    return 'Prepared CSV ($rows rows).';
  }

  @override
  String webCsvExported(int rows) {
    return 'Exported CSV ($rows bills).';
  }

  @override
  String get webMyShift => 'My shift';

  @override
  String get webMySalesToday => 'My sales today';

  @override
  String get webAverageBill => 'Average bill';

  @override
  String get webYourAverage => 'Your average';

  @override
  String get webCashSales => 'Cash sales';

  @override
  String get webCashPaymentsOnly => 'Cash payments only';

  @override
  String get webMyBills => 'My bills';

  @override
  String get webNoBillsYet => 'No bills completed yet';

  @override
  String get webCashierReadOnlyNote =>
      'Products are read-only for cashiers. Ask the stock keeper or owner to change prices or stock.';

  @override
  String webActiveProductsCount(int count) {
    return '$count active products';
  }

  @override
  String get webAddProduct => 'Add product';

  @override
  String get webEditProduct => 'Edit product';

  @override
  String get webEditThreshold => 'Edit threshold';

  @override
  String get webSaveProduct => 'Save product';

  @override
  String get webProductName => 'Product name';

  @override
  String get webBarcode => 'Barcode';

  @override
  String get webSku => 'SKU';

  @override
  String get webCategory => 'Category';

  @override
  String get webCostPriceInr => 'Cost price (₹)';

  @override
  String get webSellPriceInr => 'Sell price (₹)';

  @override
  String get webTaxRatePercent => 'Tax rate (%)';

  @override
  String get webOpeningStock => 'Opening stock';

  @override
  String get webLowStockThreshold => 'Low-stock threshold';

  @override
  String get webDescriptionOptional => 'Description (optional)';

  @override
  String get webSearchProductsHint => 'Search by name, SKU or barcode';

  @override
  String get webAllProducts => 'All products';

  @override
  String get webNoMatchingProducts => 'No matching products';

  @override
  String get webColProduct => 'Product';

  @override
  String get webColCost => 'Cost';

  @override
  String get webColPrice => 'Price';

  @override
  String get webColStock => 'Stock';

  @override
  String get webColStatus => 'Status';

  @override
  String get webColActions => 'Actions';

  @override
  String get webDeactivateProductTitle => 'Deactivate product?';

  @override
  String webDeactivateProductMessage(String name) {
    return 'Deactivate $name?';
  }

  @override
  String get webDeactivate => 'Deactivate';

  @override
  String get webStock => 'Stock';

  @override
  String get webInventorySubtitle => 'Stock on hand, thresholds and movements';

  @override
  String get webStockValue => 'Stock value';

  @override
  String webAcrossProductsCount(int count) {
    return 'Across $count products';
  }

  @override
  String get webNeedsReorder => 'Needs reorder';

  @override
  String get webAtOrBelowThreshold => 'At or below threshold';

  @override
  String get webTotalUnits => 'Total units';

  @override
  String get webAcrossAllItems => 'Across all items';

  @override
  String get webStockLevels => 'Stock levels';

  @override
  String webAdjustStockTitle(String name) {
    return 'Adjust stock · $name';
  }

  @override
  String get webMovementType => 'Movement type';

  @override
  String get webNewStockCount => 'New stock count';

  @override
  String get webQuantity => 'Quantity';

  @override
  String get webReasonOrNote => 'Reason / note';

  @override
  String get webReasonOrNoteHint => 'Supplier delivery or stock count';

  @override
  String get webSalesSubtitle => 'Every bill from the kiosk and portal';

  @override
  String get webAllDates => 'All dates';

  @override
  String get webAllPayments => 'All payments';

  @override
  String get webAllCashiers => 'All cashiers';

  @override
  String get webTotalSales => 'Total sales';

  @override
  String webFromBills(String bills) {
    return 'From $bills';
  }

  @override
  String get webCashShare => 'Cash share';

  @override
  String webCashShareDetail(String amount) {
    return 'Cash: $amount';
  }

  @override
  String get webVoidedRefunds => 'Voided / refunds';

  @override
  String get webExcludedFromTotals => 'Excluded from totals';

  @override
  String get webBills => 'Bills';

  @override
  String get webBillsHint => 'Click a bill to see its items and payment';

  @override
  String get webNoBillsMatch => 'No bills match your filters';

  @override
  String get webColBill => 'Bill';

  @override
  String get webColCashier => 'Cashier';

  @override
  String get webColItems => 'Items';

  @override
  String get webColPayment => 'Payment';

  @override
  String get webColTotal => 'Total';

  @override
  String webBillDialogTitle(String bill, String method) {
    return 'Bill $bill · $method';
  }

  @override
  String webBillDialogSubtitle(String cashier, String status) {
    return 'Cashier: $cashier · Status: $status';
  }

  @override
  String get webReportsSubtitleStock => 'Stock valuation and unit counts';

  @override
  String get webReportsSubtitleAdmin => 'Sales, profit and stock reports';

  @override
  String get webTabSales => 'Sales';

  @override
  String get webTabProfit => 'Profit';

  @override
  String get webTabProductPerformance => 'Product performance';

  @override
  String get webTabStockValuation => 'Stock valuation';

  @override
  String get webRevenue30Days => 'Revenue, 30 days';

  @override
  String webActiveDaysCount(int count) {
    return '$count active days';
  }

  @override
  String get webCashSalesOnly => 'Cash sales only';

  @override
  String get webExcludesOtherMethods => 'Excludes Card, UPI & Other';

  @override
  String get webUnitsSold => 'Units sold';

  @override
  String get webDailySales => 'Daily sales';

  @override
  String get webLast14Days => 'Last 14 days';

  @override
  String get webSalesByPaymentMethod => 'Sales by payment method';

  @override
  String get webColPaymentMethod => 'Payment method';

  @override
  String get webColBills => 'Bills';

  @override
  String get webNoProductSalesYet => 'No product sales yet';

  @override
  String get webColUnitsSold => 'Units sold';

  @override
  String get webColRevenue => 'Revenue';

  @override
  String get webNoStockValuation => 'No stock valuation available';

  @override
  String get webColCostValue => 'Cost value';

  @override
  String get webColRetailValue => 'Retail value';

  @override
  String get webUsersSubtitle => 'Who can sign in and what they can do';

  @override
  String get webAddUser => 'Add user';

  @override
  String get webAllUsers => 'All users';

  @override
  String get webColUser => 'User';

  @override
  String get webColRole => 'Role';

  @override
  String get webDisplayName => 'Display name';

  @override
  String get webKioskPinOptional => 'Kiosk PIN (optional)';

  @override
  String get webCreateUser => 'Create user';

  @override
  String webChangeRoleTitle(String name) {
    return 'Change role · $name';
  }

  @override
  String get webDeactivateUserTitle => 'Deactivate user?';

  @override
  String get webRoles => 'Roles';

  @override
  String get webRolesSubtitle => 'What each role can do';

  @override
  String get webRoleDescAdmin =>
      'Everything, including users, prices and reports';

  @override
  String get webRoleDescCashier =>
      'Sell, scan, take payment and print receipts';

  @override
  String get webRoleDescStockKeeper =>
      'Stock in, stock adjustments and low-stock alerts';

  @override
  String get webCategoriesSubtitle => 'Group products so they are easy to find';

  @override
  String get webAddCategory => 'Add category';

  @override
  String get webRenameCategory => 'Rename category';

  @override
  String get webCategoryName => 'Category name';

  @override
  String get webAllCategories => 'All categories';

  @override
  String get webCategoriesDeleteRule =>
      'A category with products cannot be deleted until those products move';

  @override
  String get webColProducts => 'Products';

  @override
  String get webMoveProductsTooltip => 'Move products before deleting';

  @override
  String get webDeleteCategoryTitle => 'Delete category?';

  @override
  String webDeleteCategoryMessage(String name) {
    return 'Delete $name?';
  }

  @override
  String get webSettingsSubtitle => 'Shop details, receipts and defaults';

  @override
  String get webSaveChanges => 'Save changes';

  @override
  String get webSavingChanges => 'Saving...';

  @override
  String get webSettingsSaved => 'Settings saved.';

  @override
  String webCouldNotSaveSettings(String error) {
    return 'Could not save settings: $error';
  }

  @override
  String get webShopProfile => 'Shop profile';

  @override
  String get webShopName => 'Shop name';

  @override
  String get webAddress => 'Address';

  @override
  String get webAddressHint => 'Enter the shop address';

  @override
  String get webCurrency => 'Currency';

  @override
  String webCurrencyValue(String code) {
    return '₹ Indian rupee ($code)';
  }

  @override
  String get webReceipts => 'Receipts';

  @override
  String get webReceiptFooter => 'Receipt footer';

  @override
  String get webInventoryKioskDefaults => 'Inventory & kiosk defaults';

  @override
  String get webKioskIdleLockMinutes => 'Kiosk idle lock (minutes)';

  @override
  String get webDevices => 'Devices';

  @override
  String get webCounter1Kiosk => 'Counter 1 kiosk';

  @override
  String get webCounter1KioskDetail => 'Windows · last seen now';

  @override
  String get webUsbScanner => 'USB barcode scanner';

  @override
  String get webUsbScannerDetail => 'Works as a keyboard · no setup';

  @override
  String get webAuditSubtitle =>
      'Every price, stock and voided-sale change, with who made it';

  @override
  String get webFilterPrices => 'Prices';

  @override
  String get webFilterStock => 'Stock';

  @override
  String get webFilterVoidedSales => 'Voided sales';

  @override
  String get webFilterUsers => 'Users';

  @override
  String get webActivity => 'Activity';

  @override
  String get webNoAuditEvents => 'No audit events';

  @override
  String get webColTime => 'Time';

  @override
  String get webColAction => 'Action';

  @override
  String get webColDetail => 'Detail';

  @override
  String get mobilePriceCheck => 'Price check';

  @override
  String get mobileCounterStock => 'Counter stock';

  @override
  String get mobileScanBarcode => 'Scan barcode';

  @override
  String get mobileSearchProducts => 'Search products';

  @override
  String get mobileScannedToday => 'Scanned today';

  @override
  String get mobileRecentlyScanned => 'Recently scanned';

  @override
  String get mobileNoCachedProducts => 'No products cached yet';

  @override
  String get mobileNoCachedSubtitle => 'Scan a barcode or pull to refresh.';

  @override
  String get mobilePointCamera => 'Point the camera at a barcode';

  @override
  String get mobileTorchOn => 'Torch on';

  @override
  String get mobileTorchOff => 'Torch off';

  @override
  String get mobileEnterSku => 'Enter SKU';

  @override
  String get mobileEnterSkuTitle => 'Enter SKU or barcode';

  @override
  String get mobileEnterSkuHint => 'e.g. 884021';

  @override
  String get mobileLookUp => 'Look up';

  @override
  String get mobileNotFound => 'Not found';

  @override
  String mobileNotFoundDetail(String code) {
    return 'No product matched \"$code\".';
  }

  @override
  String get mobileSearchBySkuOrName => 'Search by SKU or name';

  @override
  String get mobileLastScan => 'Last scan';

  @override
  String get mobileProductTitle => 'Product';

  @override
  String mobileCostLabel(String amount) {
    return 'Cost $amount';
  }

  @override
  String get mobileOnHand => 'On hand';

  @override
  String mobileThresholdLabel(int count) {
    return 'Low-stock threshold $count';
  }

  @override
  String get mobileRecentMovements => 'Recent movements';

  @override
  String get mobileNoRecentMovements => 'No recent movements';

  @override
  String mobileBalanceLabel(int count) {
    return 'Bal $count';
  }

  @override
  String get mobileStockInTitle => 'Stock in';

  @override
  String mobileInStockNow(int count) {
    return '$count in stock now';
  }

  @override
  String get mobileNoteOptional => 'Note (optional)';

  @override
  String get mobileAddNoteHint => 'Add a note';

  @override
  String mobileStockInSaved(int count) {
    return 'Saved! New stock count: $count';
  }

  @override
  String get mobileSaveStockIn => 'Save stock in';

  @override
  String mobileLowStockThresholdCount(int count, int threshold) {
    return '$count left · threshold $threshold';
  }

  @override
  String mobileLowStockCountSummary(int count) {
    return '$count items at or below their threshold';
  }

  @override
  String get mobileFilterLow => 'Low';

  @override
  String get mobileFilterOut => 'Out';

  @override
  String get mobileServer => 'Server';

  @override
  String get mobileServerAddress => 'Server address';

  @override
  String get mobileChangeServer => 'Change server';

  @override
  String mobileServerDisplay(String url) {
    return 'Server: $url';
  }

  @override
  String get mobileScanner => 'Scanner';

  @override
  String get mobilePhoneCamera => 'Phone camera';

  @override
  String get mobileDefault => 'Default';

  @override
  String get mobileBluetoothScanner => 'Bluetooth scanner';

  @override
  String get mobileNotPaired => 'Not paired';

  @override
  String mobileDefaultThresholdUnits(int count) {
    return '$count units';
  }

  @override
  String get mobileAccount => 'Account';

  @override
  String mobileSignedInAs(String name) {
    return 'Signed in as $name';
  }

  @override
  String mobileRoleLabel(String role) {
    return 'Role: $role';
  }

  @override
  String mobileVersion(String version) {
    return 'Version $version';
  }

  @override
  String get mobileNoConnection => 'No connection';

  @override
  String mobileOfflineSyncDetail(String time) {
    return 'Showing stock from $time. Changes will sync when you are back online.';
  }

  @override
  String get mobileOfflineEarlier => 'earlier';

  @override
  String get mobileOfflineStockBlocked =>
      'No connection. Stock changes need to be saved when you are back online.';

  @override
  String get errNetwork =>
      'Cannot reach the server. Check your connection and try again.';

  @override
  String get errUnauthorized => 'Your session expired. Please sign in again.';

  @override
  String get errForbidden =>
      'You do not have permission to perform this action.';

  @override
  String get errInvalidCredentials => 'Invalid username, password, or PIN.';

  @override
  String get errRateLimited =>
      'Too many failed login attempts. Please wait 15 minutes and try again.';

  @override
  String get errStockInsufficient =>
      'Not enough stock available for this change.';

  @override
  String get errSaleUnderpayment =>
      'Amount tendered is less than the total due.';

  @override
  String get errDuplicateSku => 'A product with this SKU already exists.';

  @override
  String get errDuplicateBarcode =>
      'A product with this barcode already exists.';

  @override
  String get errCategoryNotEmpty =>
      'Move or remove products in this category before deleting it.';

  @override
  String get errDuplicateUsername => 'This username is already taken.';

  @override
  String get errCannotDeactivateSelf =>
      'You cannot deactivate your own account.';

  @override
  String get errProductNotFound => 'Product not found.';

  @override
  String get errCategoryNotFound => 'Category not found.';

  @override
  String get errCategoryDuplicate =>
      'A category with this name already exists.';

  @override
  String get errCategoryNameRequired => 'Category name is required.';

  @override
  String get errProductRequiredFields => 'Product name and SKU are required.';

  @override
  String get errProductNegativeValues =>
      'Prices and stock quantities cannot be negative.';

  @override
  String get errStockNegativeQuantity => 'Quantity cannot be negative.';

  @override
  String get errStockZeroQuantity => 'Quantity must be greater than zero.';

  @override
  String get errSaleLinesRequired => 'Add at least one item to the sale.';

  @override
  String get errSaleProductInactive =>
      'One or more selected products are inactive.';

  @override
  String get errSaleVoidReasonRequired =>
      'Please enter a reason to void this sale.';

  @override
  String get errSaleAlreadyVoided => 'This sale has already been voided.';

  @override
  String get errSettingsRequired => 'Shop name and currency code are required.';

  @override
  String get errSettingsInvalid =>
      'Tax rate, threshold, and idle lock minutes must be valid.';

  @override
  String get errUserFieldsRequired =>
      'Username, display name, and password are required.';

  @override
  String get errUnknown => 'Something went wrong. Please try again.';

  @override
  String get timeJustNow => 'Just now';

  @override
  String timeMinutesAgo(int minutes) {
    return '$minutes min ago';
  }

  @override
  String timeHoursAgo(int hours) {
    return '$hours hr ago';
  }

  @override
  String get webSalesTrend30Days => '30-day sales trend';

  @override
  String get webDailyRevenue30Days => 'Daily revenue, last 30 days';

  @override
  String get webStockHealth => 'Stock health';

  @override
  String get webOverallCatalog => 'Overall catalog status';

  @override
  String get webPaymentMix => 'Payment mix';

  @override
  String get webLast30Days => 'Last 30 days';

  @override
  String get webTopProductsChart => 'Top products by revenue';

  @override
  String get webStockByCategory => 'Stock value by category';
}
