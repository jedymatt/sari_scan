// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Sari Scan';

  @override
  String get mgaUtang => 'Debts';

  @override
  String get settings => 'Settings';

  @override
  String get appearance => 'Appearance';

  @override
  String get systemDefault => 'Same as phone';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get pointCameraAtBarcode => 'Point camera at a barcode';

  @override
  String get editProduct => 'Edit product';

  @override
  String get productName => 'Product name';

  @override
  String get price => 'Price';

  @override
  String get pleaseEnterProductName => 'Please enter a product name';

  @override
  String get pleaseEnterPrice => 'Please enter a price';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get deleteProduct => 'Delete product';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String productDeleted(String productName) {
    return '$productName deleted';
  }

  @override
  String get searchByNameOrBarcode => 'Name or barcode';

  @override
  String get noProductsYet => 'No products yet';

  @override
  String get scanBarcodeToAddFirstProduct =>
      'Scan a barcode to add your first product';

  @override
  String productCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products',
      one: '1 product',
    );
    return '$_temp0';
  }

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get cebuano => 'Cebuano';

  @override
  String get noCustomersYet => 'No customers yet';

  @override
  String get addFirstCustomer => 'Add a customer to start tracking debts';

  @override
  String get searchCustomers => 'Search name or phone';

  @override
  String get totalOutstanding => 'Total debt';

  @override
  String get trash => 'Trash';

  @override
  String get addCustomer => 'Add customer';

  @override
  String get editCustomer => 'Edit customer';

  @override
  String get customerName => 'Name';

  @override
  String get pleaseEnterCustomerName => 'Please enter a name';

  @override
  String get phoneOptional => 'Phone (optional)';

  @override
  String get saveCustomer => 'Save customer';

  @override
  String get settled => 'Settled';

  @override
  String get amount => 'Amount';

  @override
  String get pleaseEnterAmount => 'Please enter an amount';

  @override
  String get pleaseEnterValidAmount => 'Enter an amount greater than zero';

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String get moveToTrash => 'Move to Trash';

  @override
  String get restore => 'Restore';

  @override
  String get deletePermanently => 'Delete permanently';

  @override
  String get undo => 'Undo';

  @override
  String get restored => 'Restored';

  @override
  String deletesInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Deletes in $count days',
      one: 'Deletes in 1 day',
      zero: 'Deletes today',
    );
    return '$_temp0';
  }

  @override
  String get noTrashedCustomers => 'Trash is empty';

  @override
  String confirmDeleteCustomer(String name) {
    return 'Delete $name and all their records? This can\'t be undone.';
  }

  @override
  String customerDeleted(String name) {
    return '$name deleted';
  }

  @override
  String outstandingBalanceWarning(String amount) {
    return 'Outstanding balance: $amount';
  }

  @override
  String get noEntriesYet => 'No debts or payments yet';

  @override
  String duplicateNameHint(String name) {
    return 'You already have a \"$name\". Add a nickname to tell them apart, like \"Jun Tricycle\".';
  }

  @override
  String get scan => 'Scan';

  @override
  String get products => 'Products';

  @override
  String get addProduct => 'Add product';

  @override
  String get saveAndScanNext => 'Save and scan next';

  @override
  String get notInListYet => 'Not in your list yet';

  @override
  String get priceAboveZero => 'Enter a price above zero';

  @override
  String get backToTop => 'Back to top';

  @override
  String amountTooLarge(String max) {
    return 'Enter $max or less';
  }

  @override
  String get useNumbersOnly => 'Use numbers only, like 1000 or 12.50';

  @override
  String nameSaved(String name) {
    return '$name saved';
  }

  @override
  String get saveFailed => 'Not saved. Try again.';

  @override
  String get loadFailed => 'Could not load your list';

  @override
  String get tryAgain => 'Try again';

  @override
  String get cameraBlocked => 'The camera is blocked';

  @override
  String get cameraBlockedHelp => 'Allow the camera in phone Settings to scan';

  @override
  String get cameraFailed => 'The camera did not start';

  @override
  String get flashlight => 'Flashlight';

  @override
  String get close => 'Close';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get sort => 'Sort';

  @override
  String get sortByName => 'A-Z';

  @override
  String get sortNewest => 'Newest';

  @override
  String get sortBiggest => 'Biggest debt';

  @override
  String noMatchFor(String query) {
    return 'No match for \"$query\"';
  }

  @override
  String get scanInstead => 'Scan it instead';

  @override
  String get scanFirstProduct => 'Scan your first product';

  @override
  String addNamed(String name) {
    return 'Add \"$name\"';
  }

  @override
  String owingCount(int count) {
    return '$count owing';
  }

  @override
  String get owes => 'Owes';

  @override
  String get storeOwes => 'Store owes';

  @override
  String storeOwesAmount(String amount) {
    return 'Store owes $amount';
  }

  @override
  String get utang => 'Debt';

  @override
  String get bayad => 'Payment';

  @override
  String utangFor(String name) {
    return 'Debt: $name';
  }

  @override
  String bayadFrom(String name) {
    return 'Payment: $name';
  }

  @override
  String paidInFull(String amount) {
    return 'Paid in full $amount';
  }

  @override
  String balanceAfter(String balance) {
    return 'Balance after: $balance';
  }

  @override
  String entryBalance(String balance) {
    return 'Balance $balance';
  }

  @override
  String get saveUtang => 'Save debt';

  @override
  String get saveBayad => 'Save payment';

  @override
  String utangAdded(String amount) {
    return 'Debt added: $amount';
  }

  @override
  String bayadAdded(String amount) {
    return 'Payment added: $amount';
  }

  @override
  String get editEntry => 'Edit entry';

  @override
  String get entrySaved => 'Entry changed';

  @override
  String get entryDeleted => 'Entry deleted';

  @override
  String lastEntry(String date) {
    return 'Last entry $date';
  }

  @override
  String get today => 'Today';

  @override
  String customerMovedToTrash(String name, int days) {
    return '$name moved to Trash. Deletes in $days days.';
  }

  @override
  String get noBarcode => 'No barcode';

  @override
  String get saveProduct => 'Save product';

  @override
  String get discardChanges => 'Discard what you typed?';

  @override
  String get discard => 'Discard';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String get openPhoneSettings => 'Open phone settings';

  @override
  String get sortOldest => 'Oldest debt';

  @override
  String owingSince(String date) {
    return 'Since $date';
  }

  @override
  String showOlderEntries(int count) {
    return 'Show older entries ($count)';
  }

  @override
  String openNamed(String name) {
    return 'Open $name';
  }

  @override
  String get total => 'Total';

  @override
  String get pickCustomer => 'Tap a customer to see their debts';

  @override
  String get howMany => 'How many?';

  @override
  String get done => 'Done';

  @override
  String itemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get listAsUtang => 'List as debt';

  @override
  String get clearTotal => 'Clear total';

  @override
  String get whoseUtang => 'Whose debt?';

  @override
  String addOne(String name) {
    return 'Add one $name';
  }

  @override
  String removeOne(String name) {
    return 'Remove one $name';
  }

  @override
  String get leaveTotal => 'Leave and clear the total?';

  @override
  String get leave => 'Leave';

  @override
  String get stay => 'Stay';

  @override
  String get yourData => 'Your data';

  @override
  String get savedOnPhone => 'Your products and debts are saved on this phone.';
}
