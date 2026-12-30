import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:sari_scan/components/brand/empty_state.dart';
import 'package:sari_scan/components/brand/scan_brackets.dart';
import 'package:sari_scan/components/brand/snap_on_found.dart';
import 'package:sari_scan/components/product_detail_overlay_content.dart';
import 'package:sari_scan/components/running_total_bar.dart';
import 'package:sari_scan/components/scan_result_card.dart';
import 'package:sari_scan/core/currency.dart';
import 'package:sari_scan/core/feedback.dart';
import 'package:sari_scan/core/motion.dart';
import 'package:sari_scan/core/phone_settings.dart';
import 'package:sari_scan/core/running_total.dart';
import 'package:sari_scan/core/scan_picker.dart';
import 'package:sari_scan/db.dart';
import 'package:sari_scan/l10n/app_localizations.dart';
import 'package:sari_scan/models.dart';
import 'package:sari_scan/pages/mga_utang/pick_customer_sheet.dart';
import 'package:sari_scan/pages/product_management/product_sheet.dart';
import 'package:sari_scan/pages/quantity_sheet.dart';
import 'package:sari_scan/pages/running_total_sheet.dart';

/// How long a dismissed barcode must be out of view before it can show again.
const _dismissedCooldown = Duration(seconds: 1);

/// A product card with a one-line name at the normal text size.
const _usualCardHeight = 222.0;
const _minBracketAreaHeight = 160.0;
const _cardOnSideWidth = 720.0;

/// From the brackets to the title bar, the card and the sides of the screen.
const _bracketInset = 24.0;

class CameraPage extends StatefulWidget {
  const CameraPage({super.key});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> with WidgetsBindingObserver {
  final _camera = MobileScannerController(
    facing: CameraFacing.back,
    autoStart: false,
  );
  StreamSubscription<BarcodeCapture>? _subscription;

  Map<String, Product>? _productsByBarcode;
  bool _loadFailed = false;

  /// The barcode whose result is on screen.
  String? _scannedCode;
  String? _dismissedCode;
  Timer? _dismissedTimer;
  final _total = RunningTotal();
  bool _sheetOpen = false;
  bool _wasHidden = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _subscription = _camera.barcodes.listen(_onCapture, onError: (_) {});
    _loadProducts();
    _startCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _dismissedTimer?.cancel();
    unawaited(_subscription?.cancel());
    unawaited(_camera.dispose());
    _total.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.hidden) {
      _wasHidden = true;
      unawaited(_camera.stop());
      return;
    }
    // The permission prompt also pauses the app but never hides it. Starting
    // again after it would ask a second time, so only react to a real return,
    // such as from phone Settings.
    if (state == AppLifecycleState.resumed && _wasHidden) {
      _wasHidden = false;
      if (!_sheetOpen) _startCamera();
    }
  }

  Future<void> _startCamera() async {
    if (_camera.value.isStarting || _camera.value.isRunning) return;
    try {
      await _camera.start();
    } on MobileScannerException {
      // The scanner shows its own state through errorBuilder.
    }
  }

  Future<void> _loadProducts() async {
    try {
      final products = await queryProducts();
      if (!mounted) return;
      setState(() {
        _productsByBarcode = {
          for (final product in products)
            if (product.barcode.isNotEmpty) product.barcode: product,
        };
        _loadFailed = false;
      });
      _total.updateProducts(products);
    } catch (error, stack) {
      FlutterError.reportError(
          FlutterErrorDetails(exception: error, stack: stack));
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  void _onCapture(BarcodeCapture capture) {
    if (_sheetOpen) return;
    final code = pickBarcode(capture, current: _scannedCode);
    if (code == null || code == _scannedCode) return;
    if (code == _dismissedCode) return _holdDismissal();

    setState(() => _scannedCode = code);
    final isUnknown = _productsByBarcode?.containsKey(code) == false;
    isUnknown ? HapticFeedback.heavyImpact() : HapticFeedback.mediumImpact();
  }

  void _closeResult() {
    setState(() {
      _dismissedCode = _scannedCode;
      _scannedCode = null;
    });
    _holdDismissal();
  }

  void _holdDismissal() {
    _dismissedTimer?.cancel();
    _dismissedTimer = Timer(_dismissedCooldown, () => _dismissedCode = null);
  }

  /// Runs [open] with the camera off, then goes on scanning.
  Future<T?> _whileCameraOff<T>(Future<T?> Function() open) async {
    _sheetOpen = true;
    await _camera.stop();
    final result = await open();
    _sheetOpen = false;
    if (mounted) unawaited(_startCamera());
    return result;
  }

  Future<void> _openProductSheet(Future<ProductChange?> Function() open) async {
    final change = await _whileCameraOff(open);
    if (change == null || !mounted) return;

    await _loadProducts();
    // A saved product needs no message: its card shows the new price, and a
    // message would cover the card's button.
    if (!mounted || change.after != null) return;
    _closeResult();
    showProductChange(context, change, onUndone: _loadProducts);
  }

  Future<void> _typeCount(Product product) async {
    final line = (product: product, count: _total.countOf(product));
    final count = await _whileCameraOff(() => showQuantitySheet(context, line));
    if (count != null && mounted) _total.setCount(product, count);
  }

  Future<void> _openTotal() async {
    final customer = await _whileCameraOff(() async {
      final wantsToList = await showRunningTotalSheet(context, _total);
      if (wantsToList != true || !mounted) return null;
      return showPickCustomerSheet(context);
    });
    if (customer != null && mounted) await _listAsUtang(customer);
  }

  Future<void> _listAsUtang(Customer customer) async {
    final l10n = AppLocalizations.of(context)!;
    final amount = _total.amount;
    late int entryId;
    final saved = await trySave(() async {
      entryId = await insertEntry(
        customerId: customer.id!,
        type: UtangType.debt,
        amount: amount,
        note: _total.summary,
      );
    });
    if (!mounted) return;
    if (!saved) return showMessage(context, l10n.saveFailed);

    _total.clear();
    if (_scannedCode != null) _closeResult();
    showMessage(
      context,
      '${customer.name}: ${l10n.utangAdded(phpFormat.format(amount))}',
      onUndo: () =>
          runUndo(context, () => deleteEntry(entryId), onUndone: () {}),
    );
  }

  Future<void> _askToLeave() async {
    final l10n = AppLocalizations.of(context)!;
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.leaveTotal),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.leave),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.stay),
          ),
        ],
      ),
    );
    if (leave == true && mounted) Navigator.of(context).pop();
  }

  /// Null while there is no barcode, or the products are still loading.
  bool? get _isFound {
    final code = _scannedCode;
    return code == null ? null : _productsByBarcode?.containsKey(code);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _total,
      builder: (context, page) => PopScope(
        canPop: _total.isEmpty,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) {
            _askToLeave();
            return;
          }
          // An undo for this page would leave the list pages stale.
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
        },
        child: page!,
      ),
      child: Scaffold(
        backgroundColor: Colors.black,
        // Sheets move clear of the keyboard themselves.
        resizeToAvoidBottomInset: false,
        bottomNavigationBar: RunningTotalBar(total: _total, onTap: _openTotal),
        body: LayoutBuilder(
          builder: (context, constraints) => _buildScanner(
            _bracketAreaIn(
              constraints.biggest,
              topInset: MediaQuery.paddingOf(context).top,
            ),
            cardAlignment: _hasCardOnSide(constraints.biggest)
                ? Alignment.bottomRight
                : Alignment.bottomCenter,
          ),
        ),
      ),
    );
  }

  /// The space that the title bar and a usual product card leave. Only a guide
  /// for aiming: a barcode is read anywhere on screen, as it would be ignored
  /// for sticking out even a little.
  Rect _bracketAreaIn(Size size, {required double topInset}) {
    final top = topInset + _TopBar.height;
    if (_hasCardOnSide(size)) {
      return Rect.fromLTRB(
          0, top, size.width - ScanResultCard.outerWidth, size.height);
    }
    final bottom = size.height - _usualCardHeight - ScanResultCard.bottomMargin;
    return Rect.fromLTWH(
        0, top, size.width, max(bottom - top, _minBracketAreaHeight));
  }

  /// A wide, short screen has too little height for the card to be below the
  /// brackets.
  static bool _hasCardOnSide(Size size) =>
      size.width >= _cardOnSideWidth && size.width > size.height;

  Widget _buildScanner(
    Rect bracketArea, {
    required Alignment cardAlignment,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Stack(
      fit: StackFit.expand,
      children: [
        MobileScanner(
          controller: _camera,
          fit: BoxFit.cover,
          errorBuilder: (context, error) => _CameraError(
            error: error,
            onRetry: _startCamera,
          ),
        ),
        ValueListenableBuilder(
          valueListenable: _camera,
          builder: (context, state, child) =>
              state.error == null ? child! : const SizedBox.shrink(),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fromRect(
                rect: bracketArea.deflate(_bracketInset),
                // The dark edge keeps gold visible on white packaging.
                child: IgnorePointer(
                  child: SnapOnFound(
                    foundCode: _productsByBarcode?[_scannedCode]?.barcode,
                    child: ScanBrackets(
                      color: Colors.black54,
                      strokeWidth: 10,
                      armLength: 40,
                      child: Padding(
                        // Centers the thinner stroke on the wider one.
                        padding: const EdgeInsets.all(2.5),
                        child: ScanBrackets(
                          color: colorScheme.tertiaryContainer,
                          strokeWidth: 5,
                          armLength: 40,
                          child: const SizedBox.expand(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Align(
                alignment: cardAlignment,
                child: SafeArea(
                  top: false,
                  child: _AnimatedResult(
                    code: _scannedCode,
                    isFound: _isFound,
                    child: _buildResult(),
                  ),
                ),
              ),
            ],
          ),
        ),
        Align(
          alignment: Alignment.topCenter,
          child: _TopBar(camera: _camera),
        ),
      ],
    );
  }

  Widget _buildResult() {
    final l10n = AppLocalizations.of(context)!;
    final products = _productsByBarcode;
    if (_loadFailed) {
      return ScanResultCard(
        children: [
          Text(l10n.loadFailed, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton(onPressed: _loadProducts, child: Text(l10n.tryAgain)),
        ],
      );
    }

    final code = _scannedCode;
    if (code == null) return const _Hint();
    if (products == null) {
      return const ScanResultCard(children: [CircularProgressIndicator()]);
    }

    final product = products[code];
    if (product == null) {
      return _UnknownProductCard(
        barcode: code,
        onAdd: () => _openProductSheet(
            () => showAddProductSheet(context, barcode: code)),
        onClose: _closeResult,
      );
    }
    return ListenableBuilder(
      listenable: _total,
      builder: (context, _) => ProductDetailOverlayContent(
        productName: product.name,
        price: product.price,
        count: _total.countOf(product),
        onAdd: () {
          HapticFeedback.lightImpact();
          _total.addOne(product);
        },
        onRemove: () => _total.removeOne(product),
        onTypeCount: () => _typeCount(product),
        onEdit: () => _openProductSheet(
            () => showEditProductSheet(context, product: product)),
        onClose: _closeResult,
      ),
    );
  }
}

/// Slides each new result up from the bottom, including when a barcode that
/// was not in the list has just been added.
class _AnimatedResult extends StatelessWidget {
  const _AnimatedResult({
    required this.code,
    required this.isFound,
    required this.child,
  });

  final String? code;
  final bool? isFound;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final start = Tween(begin: const Offset(0, 0.2), end: Offset.zero);
    return AnimatedSwitcher(
      duration: Motion.of(context, Motion.standard),
      reverseDuration: Duration.zero,
      switchInCurve: Motion.curve,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child:
            SlideTransition(position: start.animate(animation), child: child),
      ),
      child: KeyedSubtree(key: ValueKey((code, isFound)), child: child),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.camera});

  static const _verticalPadding = 6.0;

  /// Without the status bar.
  static const height = kMinInteractiveDimension + 2 * _verticalPadding;

  final MobileScannerController camera;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ColoredBox(
      color: Colors.black54,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: _verticalPadding),
          child: IconTheme.merge(
            data: const IconThemeData(color: Colors.white),
            child: Row(
              children: [
                const BackButton(color: Colors.white),
                Expanded(
                  child: Text(
                    l10n.scan,
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(color: Colors.white),
                  ),
                ),
                ValueListenableBuilder(
                  valueListenable: camera,
                  builder: (context, state, _) {
                    if (state.torchState == TorchState.unavailable) {
                      return const SizedBox(width: 16);
                    }
                    final isOn = state.torchState == TorchState.on;
                    return IconButton(
                      tooltip: l10n.flashlight,
                      isSelected: isOn,
                      color: Colors.white,
                      onPressed: state.isRunning ? camera.toggleTorch : null,
                      icon: Icon(isOn ? Icons.flash_on : Icons.flash_off),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(24),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        AppLocalizations.of(context)!.pointCameraAtBarcode,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white, fontSize: 16),
      ),
    );
  }
}

class _UnknownProductCard extends StatelessWidget {
  const _UnknownProductCard({
    required this.barcode,
    required this.onAdd,
    required this.onClose,
  });

  final String barcode;
  final VoidCallback onAdd;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return ScanResultCard(
      onClose: onClose,
      children: [
        const Icon(Icons.help_outline, size: 32),
        const SizedBox(height: 4),
        Text(
          l10n.notInListYet,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: 4),
        Text(barcode, style: theme.textTheme.bodyLarge),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.add),
          label: Text(l10n.addProduct),
        ),
      ],
    );
  }
}

class _CameraError extends StatelessWidget {
  const _CameraError({required this.error, required this.onRetry});

  final MobileScannerException error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isBlocked =
        error.errorCode == MobileScannerErrorCode.permissionDenied;

    return ColoredBox(
      color: Theme.of(context).colorScheme.surface,
      child: EmptyState(
        icon: Icons.no_photography_outlined,
        title: isBlocked ? l10n.cameraBlocked : l10n.cameraFailed,
        message: isBlocked ? l10n.cameraBlockedHelp : null,
        actionLabel: isBlocked ? l10n.openPhoneSettings : l10n.tryAgain,
        onAction: isBlocked ? openPhoneSettings : onRetry,
        secondaryLabel: isBlocked ? l10n.tryAgain : null,
        onSecondary: onRetry,
      ),
    );
  }
}
