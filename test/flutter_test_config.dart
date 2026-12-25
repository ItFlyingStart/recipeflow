import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  // A tap that hits nothing would otherwise only print a warning.
  WidgetController.hitTestWarningShouldBeFatal = true;
  await testMain();
}
