import 'package:material_ui/material_ui.dart';
import 'package:sari_scan/core/motion.dart';
import 'package:sari_scan/l10n/app_localizations.dart';

/// Opens [form] in a bottom sheet that scrolls and stays clear of both the
/// keyboard and the system navigation bar.
Future<T?> showFormSheet<T>(BuildContext context, {required Widget form}) {
  return showScrollableSheet(
    context,
    scrollable: SingleChildScrollView(padding: sheetPadding, child: form),
  );
}

const sheetPadding = EdgeInsets.fromLTRB(16, 12, 16, 16);

/// Like [showFormSheet], for content that brings its own scroll view, such as
/// a list too long to build all at once.
Future<T?> showScrollableSheet<T>(
  BuildContext context, {
  required Widget scrollable,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    // Dragging would close the sheet without asking to discard changes.
    enableDrag: false,
    showDragHandle: false,
    sheetAnimationStyle: const AnimationStyle(
      duration: Motion.standard,
      reverseDuration: Motion.quick,
    ),
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(top: false, child: scrollable),
    ),
  );
}

/// A sheet's heading, with any [actions] and a close button.
class SheetTitle extends StatelessWidget {
  const SheetTitle(this.title, {super.key, this.actions = const []});

  final String title;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.titleLarge),
          ),
          ...actions,
          IconButton(
            tooltip: AppLocalizations.of(context)!.close,
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.close),
          ),
        ],
      ),
    );
  }
}

/// Says inside the sheet that saving failed, leaving the typed values alone.
class SaveFailedText extends StatelessWidget {
  const SaveFailedText(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Semantics(
        liveRegion: true,
        child: Text(
          message,
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: theme.colorScheme.error),
        ),
      ),
    );
  }
}
