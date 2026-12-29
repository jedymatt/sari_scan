// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Cebuano (`ceb`).
class AppLocalizationsCeb extends AppLocalizations {
  AppLocalizationsCeb([String locale = 'ceb']) : super(locale);

  @override
  String get appTitle => 'Sari Scan';

  @override
  String get mgaUtang => 'Mga Utang';

  @override
  String get settings => 'Mga Setting';

  @override
  String get appearance => 'Dagway';

  @override
  String get systemDefault => 'Pareho sa phone';

  @override
  String get light => 'Hayag';

  @override
  String get dark => 'Ngitngit';

  @override
  String get pointCameraAtBarcode => 'Itutok ang camera sa barcode';

  @override
  String get editProduct => 'Usba ang Produkto';

  @override
  String get productName => 'Ngalan sa Produkto';

  @override
  String get price => 'Presyo';

  @override
  String get pleaseEnterProductName => 'Palihug isulod ang ngalan sa produkto';

  @override
  String get pleaseEnterPrice => 'Palihug isulod ang presyo';

  @override
  String get saveChanges => 'I-save ang mga Kausaban';

  @override
  String get deleteProduct => 'Papasa ang produkto';

  @override
  String get cancel => 'Kanselahon';

  @override
  String get delete => 'Papasa';

  @override
  String productDeleted(String productName) {
    return 'Napapas ang $productName';
  }

  @override
  String get searchByNameOrBarcode => 'Ngalan o barcode';

  @override
  String get noProductsYet => 'Wala pay produkto';

  @override
  String get scanBarcodeToAddFirstProduct =>
      'I-scan ang barcode aron makadugang sa imong unang produkto';

  @override
  String productCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ka produkto',
      one: '1 ka produkto',
    );
    return '$_temp0';
  }

  @override
  String get language => 'Pinulongan';

  @override
  String get english => 'English';

  @override
  String get cebuano => 'Binisaya';

  @override
  String get noCustomersYet => 'Wala pay suki';

  @override
  String get addFirstCustomer =>
      'Pagdugang ug suki aron masugdan ang pagsubay sa utang';

  @override
  String get searchCustomers => 'Pangitaa ang ngalan o telepono';

  @override
  String get totalOutstanding => 'Kinatibuk-ang Utang';

  @override
  String get trash => 'Basura';

  @override
  String get addCustomer => 'Idugang ang suki';

  @override
  String get editCustomer => 'Usba ang Suki';

  @override
  String get customerName => 'Ngalan';

  @override
  String get pleaseEnterCustomerName => 'Palihug pagbutang ug ngalan';

  @override
  String get phoneOptional => 'Telepono (opsyonal)';

  @override
  String get saveCustomer => 'I-save ang Suki';

  @override
  String get settled => 'Bayad na';

  @override
  String get amount => 'Kantidad';

  @override
  String get pleaseEnterAmount => 'Palihug pagbutang ug kantidad';

  @override
  String get pleaseEnterValidAmount =>
      'Pagbutang ug kantidad nga labaw sa zero';

  @override
  String get noteOptional => 'Nota (opsyonal)';

  @override
  String get moveToTrash => 'Ibutang sa Basura';

  @override
  String get restore => 'Ibalik';

  @override
  String get deletePermanently => 'Papasa Permanente';

  @override
  String get undo => 'Baw-ion';

  @override
  String get restored => 'Gibalik';

  @override
  String deletesInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mapapas human sa $count ka adlaw',
      one: 'Mapapas human sa 1 ka adlaw',
      zero: 'Mapapas karon',
    );
    return '$_temp0';
  }

  @override
  String get noTrashedCustomers => 'Walay sulod ang basura';

  @override
  String confirmDeleteCustomer(String name) {
    return 'Papason si $name ug tanan niyang utang? Dili na kini mabalik.';
  }

  @override
  String customerDeleted(String name) {
    return 'Gipapas si $name';
  }

  @override
  String outstandingBalanceWarning(String amount) {
    return 'Nabiling utang: $amount';
  }

  @override
  String get noEntriesYet => 'Wala pay utang o bayad';

  @override
  String duplicateNameHint(String name) {
    return 'Naa na kay suki nga \"$name\". Butangi ug angga aron dili ka malibog, pananglitan \"Jun Tricycle\".';
  }

  @override
  String get scan => 'I-scan';

  @override
  String get products => 'Mga Produkto';

  @override
  String get addProduct => 'Idugang ang produkto';

  @override
  String get saveAndScanNext => 'I-save ug i-scan ang sunod';

  @override
  String get notInListYet => 'Wala pa sa imong listahan';

  @override
  String get priceAboveZero => 'Pagbutang ug presyo nga labaw sa zero';

  @override
  String get backToTop => 'Balik sa taas';

  @override
  String amountTooLarge(String max) {
    return 'Kinahanglan dili molapas sa $max';
  }

  @override
  String get useNumbersOnly => 'Numero lang, pananglitan 1000 o 12.50';

  @override
  String nameSaved(String name) {
    return 'Na-save ang $name';
  }

  @override
  String get saveFailed => 'Wala ma-save. Sulayi pag-usab.';

  @override
  String get loadFailed => 'Dili ma-load ang listahan';

  @override
  String get tryAgain => 'Sulayi pag-usab';

  @override
  String get cameraBlocked => 'Gibabagan ang camera';

  @override
  String get cameraBlockedHelp =>
      'Tugoti ang camera sa Settings sa phone aron maka-scan';

  @override
  String get cameraFailed => 'Wala mo-andar ang camera';

  @override
  String get flashlight => 'Flashlight';

  @override
  String get close => 'Isira';

  @override
  String get clearSearch => 'Papasa ang gipangita';

  @override
  String get sort => 'Han-ay';

  @override
  String get sortByName => 'A-Z';

  @override
  String get sortNewest => 'Pinakabag-o';

  @override
  String get sortBiggest => 'Pinakadakong utang';

  @override
  String noMatchFor(String query) {
    return 'Walay nakit-an para sa \"$query\"';
  }

  @override
  String get scanInstead => 'I-scan na lang';

  @override
  String get scanFirstProduct => 'I-scan ang unang produkto';

  @override
  String addNamed(String name) {
    return 'Idugang si \"$name\"';
  }

  @override
  String owingCount(int count) {
    return '$count ang naay utang';
  }

  @override
  String get owes => 'Utang pa';

  @override
  String get storeOwes => 'Utang sa tindahan';

  @override
  String storeOwesAmount(String amount) {
    return 'Utang sa tindahan: $amount';
  }

  @override
  String get utang => 'Utang';

  @override
  String get bayad => 'Bayad';

  @override
  String utangFor(String name) {
    return 'Utang: $name';
  }

  @override
  String bayadFrom(String name) {
    return 'Bayad: $name';
  }

  @override
  String paidInFull(String amount) {
    return 'Bayad tanan $amount';
  }

  @override
  String balanceAfter(String balance) {
    return 'Balanse human niini: $balance';
  }

  @override
  String entryBalance(String balance) {
    return 'Balanse $balance';
  }

  @override
  String get saveUtang => 'I-save ang utang';

  @override
  String get saveBayad => 'I-save ang bayad';

  @override
  String utangAdded(String amount) {
    return 'Nadugang ang utang: $amount';
  }

  @override
  String bayadAdded(String amount) {
    return 'Nadugang ang bayad: $amount';
  }

  @override
  String get editEntry => 'Usba ang lista';

  @override
  String get entrySaved => 'Nausab ang lista';

  @override
  String get entryDeleted => 'Napapas ang lista';

  @override
  String lastEntry(String date) {
    return 'Kataposang lista $date';
  }

  @override
  String get today => 'Karong adlawa';

  @override
  String customerMovedToTrash(String name, int days) {
    return 'Gibalhin si $name sa Basura. Mapapas human sa $days ka adlaw.';
  }

  @override
  String get noBarcode => 'Walay barcode';

  @override
  String get saveProduct => 'I-save ang produkto';

  @override
  String get discardChanges => 'Dili i-save ang imong gisulat?';

  @override
  String get discard => 'Ayaw i-save';

  @override
  String get keepEditing => 'Padayon og sulat';

  @override
  String get openPhoneSettings => 'Ablihi ang settings sa phone';

  @override
  String get sortOldest => 'Pinakadugay nga utang';

  @override
  String owingSince(String date) {
    return 'Sukad $date';
  }

  @override
  String showOlderEntries(int count) {
    return 'Ipakita ang karaan ($count)';
  }

  @override
  String openNamed(String name) {
    return 'Ablihi si $name';
  }

  @override
  String get total => 'Total';

  @override
  String get pickCustomer => 'I-tap ang customer aron makita ang utang';

  @override
  String get howMany => 'Pila kabuok?';

  @override
  String get done => 'Human na';

  @override
  String itemCount(int count) {
    return '$count ka butang';
  }

  @override
  String get listAsUtang => 'Ilista nga utang';

  @override
  String get clearTotal => 'Papasa ang total';

  @override
  String get whoseUtang => 'Kang kinsa nga utang?';

  @override
  String addOne(String name) {
    return 'Dugangi ug usa ka $name';
  }

  @override
  String removeOne(String name) {
    return 'Kuhai ug usa ka $name';
  }

  @override
  String get leaveTotal => 'Mobiya ug papason ang total?';

  @override
  String get leave => 'Mobiya';

  @override
  String get stay => 'Magpabilin';

  @override
  String get yourData => 'Imong datos';

  @override
  String get savedOnPhone =>
      'Naa sa kini nga phone ang imong mga produkto ug utang.';
}
