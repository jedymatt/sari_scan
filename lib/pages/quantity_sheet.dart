import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:sari_scan/components/form_sheet.dart';
import 'package:sari_scan/core/running_total.dart';
import 'package:sari_scan/l10n/app_localizations.dart';

/// Asks how many of [line]'s product the customer is buying. Resolves to null
/// when it is closed without an answer.
Future<int?> showQuantitySheet(BuildContext context, TotalLine line) =>
    showFormSheet(context, form: QuantityForm(line: line));

class QuantityForm extends StatefulWidget {
  const QuantityForm({super.key, required this.line});

  final TotalLine line;

  @override
  State<QuantityForm> createState() => _QuantityFormState();
}

class _QuantityFormState extends State<QuantityForm> {
  late final _controller = TextEditingController(text: '${widget.line.count}');

  @override
  void initState() {
    super.initState();
    // Typing replaces the count that is there.
    _controller.selection =
        TextSelection(baseOffset: 0, extentOffset: _controller.text.length);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final count = int.tryParse(_controller.text);
    if (count != null) Navigator.of(context).pop(count);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetTitle(widget.line.product.name),
        const SizedBox(height: 8),
        TextField(
          controller: _controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter('${RunningTotal.maxCount}'.length),
          ],
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontWeight: FontWeight.w900),
          decoration: InputDecoration(labelText: l10n.howMany),
          // Keeps the keyboard open when there is no number to submit.
          onEditingComplete: _submit,
        ),
        const SizedBox(height: 16),
        ValueListenableBuilder(
          valueListenable: _controller,
          builder: (context, value, _) => FilledButton(
            onPressed: value.text.isEmpty ? null : _submit,
            child: Text(l10n.done),
          ),
        ),
      ],
    );
  }
}
