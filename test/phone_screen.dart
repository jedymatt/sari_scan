import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const phoneSize = Size(411, 914);

/// Call at the start of main(). The default test screen counts as a tablet.
void usePhoneScreen() {
  final view = TestWidgetsFlutterBinding.ensureInitialized()
      .platformDispatcher
      .implicitView!;
  setUp(() {
    view
      ..physicalSize = phoneSize
      ..devicePixelRatio = 1;
  });
  tearDown(view.reset);
}
