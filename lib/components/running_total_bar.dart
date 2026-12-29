import 'package:flutter/material.dart';
import 'package:sari_scan/core/currency.dart';
import 'package:sari_scan/core/motion.dart';
import 'package:sari_scan/core/running_total.dart';
import 'package:sari_scan/l10n/app_localizations.dart';

/// What the scanned items come to. Pulses on every item added.
///
/// Takes up its space even while empty. Otherwise the first item would push
/// the card above it up, and a quick second tap on "Add to total" would land
/// on "Edit product".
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
  static const _hiddenOffset = Offset(0, 0.4);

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
    final isShown = !widget.total.isEmpty;

    return Visibility(
      visible: isShown,
      maintainState: true,
      maintainAnimation: true,
      maintainSize: true,
      child: AnimatedSlide(
        offset: isShown ? Offset.zero : _hiddenOffset,
        duration: Motion.of(context, Motion.standard),
        curve: Motion.curve,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: _buildButton(AppLocalizations.of(context)!),
        ),
      ),
    );
  }

  Widget _buildButton(AppLocalizations l10n) {
    return FilledButton(
      onPressed: widget.onTap,
      style: FilledButton.styleFrom(minimumSize: const Size(64, 56)),
      child: Row(
        children: [
          Expanded(child: Text(l10n.itemCount(_itemCount))),
          ScaleTransition(
            scale: _scale,
            alignment: Alignment.centerRight,
            child: Text(
              phpFormat.format(widget.total.amount),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}
