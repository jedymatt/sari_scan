import 'package:material_ui/material_ui.dart';
import 'package:sari_scan/core/motion.dart';

/// Opens up space for [child] when it appears, and closes it when it is null,
/// so the fields around it do not jump.
class Reveal extends StatelessWidget {
  const Reveal({super.key, required this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final content = SizedBox(width: double.infinity, child: child);
    if (Motion.isOff(context)) return content;
    return AnimatedSize(
      duration: Motion.standard,
      curve: Motion.curve,
      alignment: Alignment.topCenter,
      child: content,
    );
  }
}
