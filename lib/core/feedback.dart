import 'package:material_ui/material_ui.dart';
import 'package:sari_scan/l10n/app_localizations.dart';

const _messageDuration = Duration(seconds: 4);
const _undoDuration = Duration(seconds: 8);

/// Shows a short message in place of any earlier one, with Undo when [onUndo]
/// is given.
void showMessage(BuildContext context, String text, {VoidCallback? onUndo}) {
  final undoLabel = AppLocalizations.of(context)!.undo;

  ScaffoldMessenger.of(context)
    // Hiding would animate the old one out first, delaying the new Undo.
    ..removeCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(text),
      behavior: SnackBarBehavior.floating,
      // Flutter otherwise keeps a snackbar with an action until dismissed.
      persist: false,
      duration: onUndo == null ? _messageDuration : _undoDuration,
      action: onUndo == null
          ? null
          : SnackBarAction(label: undoLabel, onPressed: onUndo),
    ));
}

/// Runs a database write and returns whether it worked. The caller tells the
/// user, because a message cannot be seen behind an open sheet.
Future<bool> trySave(Future<void> Function() write) async {
  try {
    await write();
    return true;
  } catch (error, stack) {
    FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack));
    return false;
  }
}

/// Runs [undo], then [onUndone], or says that it failed.
Future<void> runUndo(
  BuildContext context,
  Future<void> Function() undo, {
  required VoidCallback onUndone,
}) async {
  final undone = await trySave(undo);
  if (!context.mounted) return;
  if (undone) return onUndone();
  showMessage(context, AppLocalizations.of(context)!.saveFailed);
}
