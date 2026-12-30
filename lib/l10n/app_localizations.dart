import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ceb.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ceb'),
    Locale('en')
  ];

  /// The title of the application
  ///
  /// In en, this message translates to:
  /// **'Sari Scan'**
  String get appTitle;

  /// Credit tracking feature label (Filipino term)
  ///
  /// In en, this message translates to:
  /// **'Debts'**
  String get mgaUtang;

  /// Settings page title
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// Appearance settings section
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// Theme option for system default
  ///
  /// In en, this message translates to:
  /// **'Same as phone'**
  String get systemDefault;

  /// Light theme option
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// Dark theme option
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// Hint shown when no barcode is detected
  ///
  /// In en, this message translates to:
  /// **'Point camera at a barcode'**
  String get pointCameraAtBarcode;

  /// Edit product page title
  ///
  /// In en, this message translates to:
  /// **'Edit product'**
  String get editProduct;

  /// Product name field label
  ///
  /// In en, this message translates to:
  /// **'Product name'**
  String get productName;

  /// Price field label
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// Validation error for empty product name
  ///
  /// In en, this message translates to:
  /// **'Please enter a product name'**
  String get pleaseEnterProductName;

  /// Validation error for empty price
  ///
  /// In en, this message translates to:
  /// **'Please enter a price'**
  String get pleaseEnterPrice;

  /// Save button for editing product
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// Delete product button and dialog title
  ///
  /// In en, this message translates to:
  /// **'Delete product'**
  String get deleteProduct;

  /// Cancel button label
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Delete button label in confirmation dialog
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// Snackbar message after deleting product
  ///
  /// In en, this message translates to:
  /// **'{productName} deleted'**
  String productDeleted(String productName);

  /// Search field hint text
  ///
  /// In en, this message translates to:
  /// **'Name or barcode'**
  String get searchByNameOrBarcode;

  /// Empty state title
  ///
  /// In en, this message translates to:
  /// **'No products yet'**
  String get noProductsYet;

  /// Empty state subtitle
  ///
  /// In en, this message translates to:
  /// **'Scan a barcode to add your first product'**
  String get scanBarcodeToAddFirstProduct;

  /// Product count with plural support
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 product} other{{count} products}}'**
  String productCount(int count);

  /// Language settings section
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// English language option
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// Cebuano language option
  ///
  /// In en, this message translates to:
  /// **'Cebuano'**
  String get cebuano;

  /// Empty state title for customer list
  ///
  /// In en, this message translates to:
  /// **'No customers yet'**
  String get noCustomersYet;

  /// Empty state subtitle
  ///
  /// In en, this message translates to:
  /// **'Add a customer to start tracking debts'**
  String get addFirstCustomer;

  /// Customer search hint
  ///
  /// In en, this message translates to:
  /// **'Search name or phone'**
  String get searchCustomers;

  /// Label for total owed
  ///
  /// In en, this message translates to:
  /// **'Total debt'**
  String get totalOutstanding;

  /// Trash customers filter
  ///
  /// In en, this message translates to:
  /// **'Trash'**
  String get trash;

  /// Add customer title
  ///
  /// In en, this message translates to:
  /// **'Add customer'**
  String get addCustomer;

  /// Edit customer title
  ///
  /// In en, this message translates to:
  /// **'Edit customer'**
  String get editCustomer;

  /// Customer name field label
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get customerName;

  /// Name validation error
  ///
  /// In en, this message translates to:
  /// **'Please enter a name'**
  String get pleaseEnterCustomerName;

  /// Phone field label
  ///
  /// In en, this message translates to:
  /// **'Phone (optional)'**
  String get phoneOptional;

  /// Save customer button
  ///
  /// In en, this message translates to:
  /// **'Save customer'**
  String get saveCustomer;

  /// Zero balance label
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get settled;

  /// Amount field label
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// Amount required error
  ///
  /// In en, this message translates to:
  /// **'Please enter an amount'**
  String get pleaseEnterAmount;

  /// Amount positivity error
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than zero'**
  String get pleaseEnterValidAmount;

  /// Note field label
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptional;

  /// Move a customer to trash
  ///
  /// In en, this message translates to:
  /// **'Move to Trash'**
  String get moveToTrash;

  /// Restore a customer from trash
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// Permanently delete a trashed customer
  ///
  /// In en, this message translates to:
  /// **'Delete permanently'**
  String get deletePermanently;

  /// Undo action label
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// Snackbar after restoring a customer
  ///
  /// In en, this message translates to:
  /// **'Restored'**
  String get restored;

  /// Countdown until a trashed customer is purged
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Deletes today} =1{Deletes in 1 day} other{Deletes in {count} days}}'**
  String deletesInDays(int count);

  /// Empty state for the trash tab
  ///
  /// In en, this message translates to:
  /// **'Trash is empty'**
  String get noTrashedCustomers;

  /// Delete confirmation
  ///
  /// In en, this message translates to:
  /// **'Delete {name} and all their records? This can\'t be undone.'**
  String confirmDeleteCustomer(String name);

  /// Delete snackbar
  ///
  /// In en, this message translates to:
  /// **'{name} deleted'**
  String customerDeleted(String name);

  /// Warning shown in delete dialog when customer still has an outstanding balance
  ///
  /// In en, this message translates to:
  /// **'Outstanding balance: {amount}'**
  String outstandingBalanceWarning(String amount);

  /// Empty ledger state
  ///
  /// In en, this message translates to:
  /// **'No debts or payments yet'**
  String get noEntriesYet;

  /// Soft, non-blocking suggestion shown when a new customer name matches an existing one
  ///
  /// In en, this message translates to:
  /// **'You already have a \"{name}\". Add a nickname to tell them apart, like \"Jun Tricycle\".'**
  String duplicateNameHint(String name);

  /// No description provided for @scan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get scan;

  /// No description provided for @products.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get products;

  /// No description provided for @addProduct.
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get addProduct;

  /// No description provided for @saveAndScanNext.
  ///
  /// In en, this message translates to:
  /// **'Save and scan next'**
  String get saveAndScanNext;

  /// No description provided for @notInListYet.
  ///
  /// In en, this message translates to:
  /// **'Not in your list yet'**
  String get notInListYet;

  /// No description provided for @priceAboveZero.
  ///
  /// In en, this message translates to:
  /// **'Enter a price above zero'**
  String get priceAboveZero;

  /// No description provided for @backToTop.
  ///
  /// In en, this message translates to:
  /// **'Back to top'**
  String get backToTop;

  /// Error when a price, debt or payment is too large
  ///
  /// In en, this message translates to:
  /// **'Enter {max} or less'**
  String amountTooLarge(String max);

  /// No description provided for @useNumbersOnly.
  ///
  /// In en, this message translates to:
  /// **'Use numbers only, like 1000 or 12.50'**
  String get useNumbersOnly;

  /// No description provided for @nameSaved.
  ///
  /// In en, this message translates to:
  /// **'{name} saved'**
  String nameSaved(String name);

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Not saved. Try again.'**
  String get saveFailed;

  /// No description provided for @loadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your list'**
  String get loadFailed;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @cameraBlocked.
  ///
  /// In en, this message translates to:
  /// **'The camera is blocked'**
  String get cameraBlocked;

  /// No description provided for @cameraBlockedHelp.
  ///
  /// In en, this message translates to:
  /// **'Allow the camera in phone Settings to scan'**
  String get cameraBlockedHelp;

  /// No description provided for @cameraFailed.
  ///
  /// In en, this message translates to:
  /// **'The camera did not start'**
  String get cameraFailed;

  /// No description provided for @flashlight.
  ///
  /// In en, this message translates to:
  /// **'Flashlight'**
  String get flashlight;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @sort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sort;

  /// No description provided for @sortByName.
  ///
  /// In en, this message translates to:
  /// **'A-Z'**
  String get sortByName;

  /// No description provided for @sortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get sortNewest;

  /// No description provided for @sortBiggest.
  ///
  /// In en, this message translates to:
  /// **'Biggest debt'**
  String get sortBiggest;

  /// No description provided for @noMatchFor.
  ///
  /// In en, this message translates to:
  /// **'No match for \"{query}\"'**
  String noMatchFor(String query);

  /// No description provided for @scanInstead.
  ///
  /// In en, this message translates to:
  /// **'Scan it instead'**
  String get scanInstead;

  /// No description provided for @scanFirstProduct.
  ///
  /// In en, this message translates to:
  /// **'Scan your first product'**
  String get scanFirstProduct;

  /// No description provided for @addNamed.
  ///
  /// In en, this message translates to:
  /// **'Add \"{name}\"'**
  String addNamed(String name);

  /// No description provided for @owingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} owing'**
  String owingCount(int count);

  /// No description provided for @owes.
  ///
  /// In en, this message translates to:
  /// **'Owes'**
  String get owes;

  /// No description provided for @storeOwes.
  ///
  /// In en, this message translates to:
  /// **'Store owes'**
  String get storeOwes;

  /// No description provided for @storeOwesAmount.
  ///
  /// In en, this message translates to:
  /// **'Store owes {amount}'**
  String storeOwesAmount(String amount);

  /// No description provided for @utang.
  ///
  /// In en, this message translates to:
  /// **'Debt'**
  String get utang;

  /// No description provided for @bayad.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get bayad;

  /// No description provided for @utangFor.
  ///
  /// In en, this message translates to:
  /// **'Debt: {name}'**
  String utangFor(String name);

  /// No description provided for @bayadFrom.
  ///
  /// In en, this message translates to:
  /// **'Payment: {name}'**
  String bayadFrom(String name);

  /// No description provided for @paidInFull.
  ///
  /// In en, this message translates to:
  /// **'Paid in full {amount}'**
  String paidInFull(String amount);

  /// No description provided for @balanceAfter.
  ///
  /// In en, this message translates to:
  /// **'Balance after: {balance}'**
  String balanceAfter(String balance);

  /// No description provided for @entryBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance {balance}'**
  String entryBalance(String balance);

  /// No description provided for @saveUtang.
  ///
  /// In en, this message translates to:
  /// **'Save debt'**
  String get saveUtang;

  /// No description provided for @saveBayad.
  ///
  /// In en, this message translates to:
  /// **'Save payment'**
  String get saveBayad;

  /// No description provided for @utangAdded.
  ///
  /// In en, this message translates to:
  /// **'Debt added: {amount}'**
  String utangAdded(String amount);

  /// No description provided for @bayadAdded.
  ///
  /// In en, this message translates to:
  /// **'Payment added: {amount}'**
  String bayadAdded(String amount);

  /// No description provided for @editEntry.
  ///
  /// In en, this message translates to:
  /// **'Edit entry'**
  String get editEntry;

  /// No description provided for @entrySaved.
  ///
  /// In en, this message translates to:
  /// **'Entry changed'**
  String get entrySaved;

  /// No description provided for @entryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Entry deleted'**
  String get entryDeleted;

  /// No description provided for @lastEntry.
  ///
  /// In en, this message translates to:
  /// **'Last entry {date}'**
  String lastEntry(String date);

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @customerMovedToTrash.
  ///
  /// In en, this message translates to:
  /// **'{name} moved to Trash. Deletes in {days} days.'**
  String customerMovedToTrash(String name, int days);

  /// No description provided for @noBarcode.
  ///
  /// In en, this message translates to:
  /// **'No barcode'**
  String get noBarcode;

  /// No description provided for @saveProduct.
  ///
  /// In en, this message translates to:
  /// **'Save product'**
  String get saveProduct;

  /// No description provided for @discardChanges.
  ///
  /// In en, this message translates to:
  /// **'Discard what you typed?'**
  String get discardChanges;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @keepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditing;

  /// No description provided for @openPhoneSettings.
  ///
  /// In en, this message translates to:
  /// **'Open phone settings'**
  String get openPhoneSettings;

  /// No description provided for @sortOldest.
  ///
  /// In en, this message translates to:
  /// **'Oldest debt'**
  String get sortOldest;

  /// No description provided for @owingSince.
  ///
  /// In en, this message translates to:
  /// **'Since {date}'**
  String owingSince(String date);

  /// No description provided for @showOlderEntries.
  ///
  /// In en, this message translates to:
  /// **'Show older entries ({count})'**
  String showOlderEntries(int count);

  /// No description provided for @openNamed.
  ///
  /// In en, this message translates to:
  /// **'Open {name}'**
  String openNamed(String name);

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @pickCustomer.
  ///
  /// In en, this message translates to:
  /// **'Tap a customer to see their debts'**
  String get pickCustomer;

  /// No description provided for @howMany.
  ///
  /// In en, this message translates to:
  /// **'How many?'**
  String get howMany;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @itemCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String itemCount(int count);

  /// No description provided for @listAsUtang.
  ///
  /// In en, this message translates to:
  /// **'List as debt'**
  String get listAsUtang;

  /// No description provided for @clearTotal.
  ///
  /// In en, this message translates to:
  /// **'Clear total'**
  String get clearTotal;

  /// No description provided for @whoseUtang.
  ///
  /// In en, this message translates to:
  /// **'Whose debt?'**
  String get whoseUtang;

  /// No description provided for @addOne.
  ///
  /// In en, this message translates to:
  /// **'Add one {name}'**
  String addOne(String name);

  /// No description provided for @removeOne.
  ///
  /// In en, this message translates to:
  /// **'Remove one {name}'**
  String removeOne(String name);

  /// No description provided for @leaveTotal.
  ///
  /// In en, this message translates to:
  /// **'Leave and clear the total?'**
  String get leaveTotal;

  /// No description provided for @leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leave;

  /// No description provided for @stay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get stay;

  /// No description provided for @yourData.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get yourData;

  /// No description provided for @savedOnPhone.
  ///
  /// In en, this message translates to:
  /// **'Your products and debts are saved on this phone.'**
  String get savedOnPhone;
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
      <String>['ceb', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ceb':
      return AppLocalizationsCeb();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
