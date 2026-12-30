import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:sari_scan/components/balance_text.dart';
import 'package:sari_scan/components/discard_guard.dart';
import 'package:sari_scan/components/form_sheet.dart';
import 'package:sari_scan/components/reveal.dart';
import 'package:sari_scan/core/amount.dart';
import 'package:sari_scan/core/brand_theme.dart';
import 'package:sari_scan/core/currency.dart';
import 'package:sari_scan/core/feedback.dart';
import 'package:sari_scan/db.dart';
import 'package:sari_scan/l10n/app_localizations.dart';
import 'package:sari_scan/models.dart';

typedef EntryDraft = ({UtangType type, double amount, String? note});

/// Records an utang or bayad for [customer], then offers to undo it.
/// [onChanged] runs after the entry is saved and again if it is undone.
Future<void> recordEntry(
  BuildContext context, {
  required Customer customer,
  required double balance,
  required UtangType type,
  required VoidCallback onChanged,
}) async {
  late int entryId;
  final draft = await showFormSheet<EntryDraft>(
    context,
    form: AddEntryForm(
      type: type,
      customerName: customer.name,
      balance: balance,
      onSave: (draft) async {
        entryId = await insertEntry(
          customerId: customer.id!,
          type: draft.type,
          amount: draft.amount,
          note: draft.note,
        );
      },
    ),
  );
  if (draft == null || !context.mounted) return;

  HapticFeedback.lightImpact();
  onChanged();
  final l10n = AppLocalizations.of(context)!;
  final amount = phpFormat.format(draft.amount);
  showMessage(
    context,
    draft.type == UtangType.debt
        ? l10n.utangAdded(amount)
        : l10n.bayadAdded(amount),
    onUndo: () => runUndo(
      context,
      () => deleteEntry(entryId),
      onUndone: onChanged,
    ),
  );
}

/// Form for a new entry, or for correcting [entry].
class AddEntryForm extends StatefulWidget {
  const AddEntryForm({
    super.key,
    required this.type,
    required this.onSave,
    this.customerName = '',
    this.balance = 0,
    this.entry,
    this.onDelete,
  });

  final UtangType type;
  final String customerName;

  /// What the customer owes, leaving out [entry].
  final double balance;
  final UtangEntry? entry;
  final Future<void> Function(EntryDraft draft) onSave;
  final VoidCallback? onDelete;

  @override
  State<AddEntryForm> createState() => _AddEntryFormState();
}

class _AddEntryFormState extends State<AddEntryForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  late UtangType _type = widget.type;
  bool _saving = false;
  bool _saveFailed = false;

  bool get _isDebt => _type == UtangType.debt;

  bool get _canSettle => !_isDebt && widget.entry == null && widget.balance > 0;

  bool get _isPaidInFull => _canSettle && _balanceAfter() == 0;

  /// Most customers pay everything they owe, so a new bayad starts there.
  String _initialAmount() {
    final entry = widget.entry;
    if (entry != null) return editableAmount(entry.amount);
    return _canSettle ? editableAmount(widget.balance) : '';
  }

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(text: _initialAmount());
    // Selected so that typing replaces it.
    _amountController.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _amountController.text.length,
    );
    _noteController = TextEditingController(text: widget.entry?.note);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    final note = _noteController.text.trim();
    final draft = (
      type: _type,
      amount: parseAmount(_amountController.text)!,
      note: note.isEmpty ? null : note,
    );

    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    final saved = await trySave(() => widget.onSave(draft));
    if (!mounted) return;
    if (saved) return Navigator.of(context).pop(draft);
    setState(() {
      _saving = false;
      _saveFailed = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return DiscardGuard(
      fields: [_amountController, _noteController],
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetTitle(
              _title(l10n),
              actions: [
                if (widget.onDelete != null)
                  IconButton(
                    tooltip: l10n.delete,
                    onPressed: _saving ? null : widget.onDelete,
                    color: colorScheme.error,
                    icon: const Icon(Icons.delete_outline),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (widget.entry != null) ...[
              SegmentedButton<UtangType>(
                segments: [
                  ButtonSegment(value: UtangType.debt, label: Text(l10n.utang)),
                  ButtonSegment(
                      value: UtangType.payment, label: Text(l10n.bayad)),
                ],
                selected: {_type},
                onSelectionChanged: (types) =>
                    setState(() => _type = types.first),
              ),
              const SizedBox(height: 12),
            ],
            TextFormField(
              controller: _amountController,
              autofocus: true,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.done,
              // The default also closes the keyboard, even if the form is not
              // valid yet.
              onEditingComplete: _amountController.clearComposing,
              onFieldSubmitted: (_) => _submit(),
              style: theme.textTheme.headlineMedium,
              decoration: InputDecoration(
                labelText: l10n.amount,
                prefixText: '₱ ',
              ),
              validator: (value) => _validateAmount(l10n, value ?? ''),
            ),
            const SizedBox(height: 8),
            ListenableBuilder(
              listenable: _amountController,
              builder: (context, _) => Text(
                l10n.balanceAfter(describeBalance(l10n, _balanceAfter())),
                style: theme.textTheme.bodyLarge,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _noteController,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onEditingComplete: _noteController.clearComposing,
              onFieldSubmitted: (_) => _submit(),
              decoration: InputDecoration(labelText: l10n.noteOptional),
            ),
            const SizedBox(height: 16),
            Reveal(child: _saveFailed ? SaveFailedText(l10n.saveFailed) : null),
            FilledButton(
              onPressed: _saving ? null : _submit,
              style: _isDebt
                  ? BrandTheme.utangButton(colorScheme)
                  : BrandTheme.bayadButton(colorScheme),
              child: ListenableBuilder(
                listenable: _amountController,
                builder: (context, _) => Text(_saveLabel(l10n)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _title(AppLocalizations l10n) {
    if (widget.entry != null) return l10n.editEntry;
    return _isDebt
        ? l10n.utangFor(widget.customerName)
        : l10n.bayadFrom(widget.customerName);
  }

  String _saveLabel(AppLocalizations l10n) {
    if (_isPaidInFull) return l10n.paidInFull(phpFormat.format(widget.balance));
    return _isDebt ? l10n.saveUtang : l10n.saveBayad;
  }

  double _balanceAfter() {
    final typed = parseAmount(_amountController.text);
    if (typed == null || !isValidAmount(typed)) return widget.balance;
    return roundToCentavos(widget.balance + (_isDebt ? typed : -typed));
  }

  static String? _validateAmount(AppLocalizations l10n, String text) {
    if (text.trim().isEmpty) return l10n.pleaseEnterAmount;
    final amount = parseAmount(text);
    if (amount == null) return l10n.useNumbersOnly;
    if (amount > maxAmount) {
      return l10n.amountTooLarge(phpFormat.format(maxAmount));
    }
    if (!isValidAmount(amount)) return l10n.pleaseEnterValidAmount;
    return null;
  }
}
