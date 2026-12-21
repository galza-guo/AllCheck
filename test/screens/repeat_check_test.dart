import 'package:flutter_test/flutter_test.dart';

import '../support/repeat_check.dart';

void main() {
  testWidgets(
    'one-time, recurring and future items through the UI',
    repeatCheck,
  );
}
