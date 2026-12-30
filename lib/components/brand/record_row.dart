import 'package:material_ui/material_ui.dart';

/// One line in any list: a name on the left, its money on the right.
class RecordRow extends StatelessWidget {
  const RecordRow({
    super.key,
    required this.title,
    required this.amount,
    this.subtitle,
    this.action,
    this.onTap,
    this.isSelected = false,
  });

  static const _minHeight = 72.0;
  static const _maxAmountShare = 0.42;

  final String title;
  final String? subtitle;
  final Widget amount;
  final Widget? action;
  final VoidCallback? onTap;

  /// Marks the row whose details are open beside the list.
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    // The list may only have part of the screen.
    return LayoutBuilder(
      builder: (context, constraints) => Semantics(
        selected: isSelected,
        child: _buildRow(
          Theme.of(context),
          maxAmountWidth: constraints.maxWidth * _maxAmountShare,
        ),
      ),
    );
  }

  Widget _buildRow(ThemeData theme, {required double maxAmountWidth}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: _minHeight),
        padding: EdgeInsets.fromLTRB(16, 12, action == null ? 16 : 8, 12),
        decoration: BoxDecoration(
          color: isSelected ? theme.colorScheme.surfaceContainerHigh : null,
          border: Border(
            bottom: BorderSide(color: theme.colorScheme.outlineVariant),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(fontSize: 17),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxAmountWidth),
              child: FittedBox(fit: BoxFit.scaleDown, child: amount),
            ),
            if (action != null) ...[const SizedBox(width: 8), action!],
          ],
        ),
      ),
    );
  }
}
