import 'package:material_ui/material_ui.dart';

/// A spinner that stays hidden at first, because most loads finish before it
/// could be seen as more than a flash.
class DelayedSpinner extends StatelessWidget {
  const DelayedSpinner({super.key});

  static const _delay = Duration(milliseconds: 300);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TweenAnimationBuilder(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: _delay,
        curve: const Threshold(1),
        builder: (context, opacity, child) =>
            Opacity(opacity: opacity, child: child),
        child: const CircularProgressIndicator(),
      ),
    );
  }
}
