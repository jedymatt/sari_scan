import 'package:material_ui/material_ui.dart';
import 'package:sari_scan/l10n/app_localizations.dart';

/// Asks before closing a form whose [fields] have been changed. Saving is not
/// affected, since it pops directly.
class DiscardGuard extends StatefulWidget {
  const DiscardGuard({super.key, required this.fields, required this.child});

  final List<TextEditingController> fields;
  final Widget child;

  @override
  State<DiscardGuard> createState() => _DiscardGuardState();
}

class _DiscardGuardState extends State<DiscardGuard> {
  late final List<String> _initialTexts = _texts();

  List<String> _texts() => [for (final field in widget.fields) field.text];

  bool get _isChanged {
    final texts = _texts();
    return [
      for (var i = 0; i < texts.length; i++) texts[i] != _initialTexts[i],
    ].contains(true);
  }

  @override
  void initState() {
    super.initState();
    _initialTexts;
  }

  Future<void> _askToDiscard() async {
    final l10n = AppLocalizations.of(context)!;
    final navigator = Navigator.of(context);
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.discardChanges),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.discard),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.keepEditing),
          ),
        ],
      ),
    );
    if (discard == true && mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge(widget.fields),
      builder: (context, child) => PopScope(
        canPop: !_isChanged,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _askToDiscard();
        },
        child: child!,
      ),
      child: widget.child,
    );
  }
}
