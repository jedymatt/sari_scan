import 'package:material_ui/material_ui.dart';
import 'package:sari_scan/components/brand/scan_brackets.dart';
import 'package:sari_scan/core/motion.dart';

/// Shown in place of content that is empty or could not load, with the way
/// forward as a button.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.secondaryLabel,
    this.onSecondary,
  });

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TweenAnimationBuilder(
      // Replays for another kind of state, not for each letter searched.
      key: ValueKey(icon),
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Motion.of(context, Motion.quick),
      curve: Motion.curve,
      builder: (context, opacity, child) =>
          Opacity(opacity: opacity, child: child),
      child: Center(child: _buildContent(theme)),
    );
  }

  Widget _buildContent(ThemeData theme) {
    final colorScheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ScanBrackets(
            color: colorScheme.primary,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Icon(icon, size: 48, color: colorScheme.primary),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          if (message != null) ...[
            const SizedBox(height: 4),
            Text(
              message!,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          if (actionLabel != null) ...[
            const SizedBox(height: 24),
            FilledButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
          if (secondaryLabel != null) ...[
            const SizedBox(height: 8),
            TextButton(onPressed: onSecondary, child: Text(secondaryLabel!)),
          ],
        ],
      ),
    );
  }
}
