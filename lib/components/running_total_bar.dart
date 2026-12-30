import 'package:material_ui/material_ui.dart';
import 'package:sari_scan/components/brand/thumb_bar.dart';
import 'package:sari_scan/core/currency.dart';
import 'package:sari_scan/core/motion.dart';
import 'package:sari_scan/core/running_total.dart';
import 'package:sari_scan/l10n/app_localizations.dart';

/// What the scanned items come to, along the bottom of the scan page. Pulses
/// on every item added.
///
/// Shown even while empty. If it appeared with the first item, it would push
/// the result card up, and a quick second tap on plus would miss.
class RunningTotalBar extends StatefulWidget {
  const RunningTotalBar({super.key, required this.total, required this.onTap});

  final RunningTotal total;
  final VoidCallback onTap;

  @override
  State<RunningTotalBar> createState() => _RunningTotalBarState();
}

class _RunningTotalBarState extends State<RunningTotalBar>
    with SingleTickerProviderStateMixin {
  static const _pulseScale = 1.18;
  static const _minHeight = 56.0;

  late final _pulse =
      AnimationController(vsync: this, duration: Motion.quick, value: 1);
  late final _scale = Tween(begin: _pulseScale, end: 1.0)
      .animate(CurvedAnimation(parent: _pulse, curve: Motion.curve));
  late int _itemCount = widget.total.itemCount;

  @override
  void initState() {
    super.initState();
    widget.total.addListener(_onTotalChanged);
  }

  @override
  void dispose() {
    widget.total.removeListener(_onTotalChanged);
    _pulse.dispose();
    super.dispose();
  }

  void _onTotalChanged() {
    final itemCount = widget.total.itemCount;
    final hasMore = itemCount > _itemCount;
    setState(() => _itemCount = itemCount);
    if (hasMore && !Motion.isOff(context)) _pulse.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appBar = theme.appBarTheme;
    final color = appBar.foregroundColor ?? theme.colorScheme.onPrimary;

    return ThumbBar(
      color: appBar.backgroundColor ?? theme.colorScheme.primary,
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: widget.total.isEmpty ? null : widget.onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            constraints: const BoxConstraints(minHeight: _minHeight),
            padding: const EdgeInsets.only(left: 8),
            child: IconTheme.merge(
              data: IconThemeData(color: color),
              child: DefaultTextStyle.merge(
                style: TextStyle(color: color),
                child: _buildFigures(AppLocalizations.of(context)!),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFigures(AppLocalizations l10n) {
    return Row(
      children: [
        Text(
          _itemCount == 0 ? l10n.total : l10n.itemCount(_itemCount),
          style: const TextStyle(fontSize: 16),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: ScaleTransition(
              scale: _scale,
              alignment: Alignment.centerRight,
              child: Text(
                phpFormat.format(widget.total.amount),
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 4),
        Visibility.maintain(
          visible: _itemCount > 0,
          child: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}
