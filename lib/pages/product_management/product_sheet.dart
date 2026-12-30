import 'package:material_ui/material_ui.dart';
import 'package:sari_scan/components/discard_guard.dart';
import 'package:sari_scan/components/form_sheet.dart';
import 'package:sari_scan/components/reveal.dart';
import 'package:sari_scan/core/amount.dart';
import 'package:sari_scan/core/currency.dart';
import 'package:sari_scan/core/feedback.dart';
import 'package:sari_scan/db.dart';
import 'package:sari_scan/l10n/app_localizations.dart';
import 'package:sari_scan/models.dart';

/// What the sheet did. [before] is null for a new product, [after] for a
/// deleted one.
typedef ProductChange = ({Product? before, Product? after});

/// Adds a product for [barcode], which is empty for things like eggs and
/// onions. Resolves to null when dismissed.
Future<ProductChange?> showAddProductSheet(
  BuildContext context, {
  String barcode = '',
  String initialName = '',
}) =>
    showFormSheet(
      context,
      form: ProductForm(barcode: barcode, initialName: initialName),
    );

/// Edits or deletes [product]. Resolves to null when dismissed.
Future<ProductChange?> showEditProductSheet(
  BuildContext context, {
  required Product product,
}) =>
    showFormSheet(
      context,
      form: ProductForm(barcode: product.barcode, product: product),
    );

/// Confirms an edit or a delete and offers to undo it.
void showProductChange(
  BuildContext context,
  ProductChange change, {
  required VoidCallback onUndone,
}) {
  final l10n = AppLocalizations.of(context)!;
  final (:before, :after) = change;

  if (after == null) {
    showMessage(
      context,
      l10n.productDeleted(before!.name),
      onUndo: () => runUndo(
        context,
        () => insertProduct(before),
        onUndone: onUndone,
      ),
    );
    return;
  }
  if (before == null) {
    showMessage(context, l10n.nameSaved(after.name));
    return;
  }
  showMessage(
    context,
    l10n.nameSaved(after.name),
    onUndo: () => runUndo(
      context,
      () => updateProduct(before),
      onUndone: onUndone,
    ),
  );
}

class ProductForm extends StatefulWidget {
  const ProductForm({
    super.key,
    required this.barcode,
    this.product,
    this.initialName = '',
  });

  final String barcode;
  final Product? product;

  /// Prefills the name of a new product.
  final String initialName;

  @override
  State<ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends State<ProductForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  bool _saving = false;
  bool _saveFailed = false;

  bool get _isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    _nameController =
        TextEditingController(text: product?.name ?? widget.initialName);
    final price = product == null ? '' : editableAmount(product.price);
    // Selected, so typing a new price replaces the old one.
    _priceController = TextEditingController.fromValue(TextEditingValue(
      text: price,
      selection: TextSelection(baseOffset: 0, extentOffset: price.length),
    ));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _write(
    Future<void> Function() write,
    ProductChange change,
  ) async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    final saved = await trySave(write);
    if (!mounted) return;
    if (saved) return Navigator.of(context).pop(change);
    setState(() {
      _saving = false;
      _saveFailed = true;
    });
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final before = widget.product;
    final after = Product(
      id: before?.id,
      name: _nameController.text.trim(),
      price: parseAmount(_priceController.text)!,
      barcode: widget.barcode,
    );
    _write(
      () => before == null ? insertProduct(after) : updateProduct(after),
      (before: before, after: after),
    );
  }

  void _delete() {
    final product = widget.product!;
    _write(
      () => deleteProduct(product.id!),
      (before: product, after: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return DiscardGuard(
      fields: [_nameController, _priceController],
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetTitle(
              _isEditing ? l10n.editProduct : l10n.addProduct,
              actions: [
                if (_isEditing)
                  IconButton(
                    tooltip: l10n.deleteProduct,
                    onPressed: _saving ? null : _delete,
                    color: colorScheme.error,
                    icon: const Icon(Icons.delete_outline),
                  ),
              ],
            ),
            Text(
              widget.barcode.isEmpty ? l10n.noBarcode : widget.barcode,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              autofocus: !_isEditing,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(labelText: l10n.productName),
              validator: (value) => value == null || value.trim().isEmpty
                  ? l10n.pleaseEnterProductName
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _priceController,
              autofocus: _isEditing,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.done,
              // The default also closes the keyboard, even if the form is not
              // valid yet.
              onEditingComplete: _priceController.clearComposing,
              onFieldSubmitted: (_) => _save(),
              style: theme.textTheme.headlineMedium,
              decoration: InputDecoration(
                labelText: l10n.price,
                prefixText: '₱ ',
              ),
              validator: (value) => _validatePrice(l10n, value ?? ''),
            ),
            const SizedBox(height: 16),
            Reveal(child: _saveFailed ? SaveFailedText(l10n.saveFailed) : null),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_saveLabel(l10n)),
            ),
          ],
        ),
      ),
    );
  }

  String _saveLabel(AppLocalizations l10n) {
    if (_isEditing) return l10n.saveChanges;
    return widget.barcode.isEmpty ? l10n.saveProduct : l10n.saveAndScanNext;
  }

  static String? _validatePrice(AppLocalizations l10n, String text) {
    if (text.trim().isEmpty) return l10n.pleaseEnterPrice;
    final price = parseAmount(text);
    if (price == null) return l10n.useNumbersOnly;
    if (price > maxAmount) {
      return l10n.amountTooLarge(phpFormat.format(maxAmount));
    }
    if (!isValidAmount(price)) return l10n.priceAboveZero;
    return null;
  }
}
