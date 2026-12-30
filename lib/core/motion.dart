import 'package:material_ui/material_ui.dart';

/// The app's shared animation timings.
///
/// Motion here shows what changed and never delays a tap. Amounts do not
/// count up or cross-fade, because a half-way figure looks like a real one.
abstract final class Motion {
  static const quick = Duration(milliseconds: 150);
  static const standard = Duration(milliseconds: 200);
  static const page = Duration(milliseconds: 250);
  static const curve = Curves.easeOutCubic;

  static bool isOff(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  /// [duration], or none when the phone has animations turned off.
  static Duration of(BuildContext context, Duration duration) =>
      isOff(context) ? Duration.zero : duration;
}
