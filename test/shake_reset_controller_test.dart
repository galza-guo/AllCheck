import 'package:checklist/src/shake_reset_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('triggers after two strong peaks within the detection window', () {
    final detector = ShakeResetController();
    final base = DateTime(2026, 3, 17, 9);

    expect(
      detector.addSample(
        x: 16,
        y: 1,
        z: 0,
        timestamp: base,
      ),
      isFalse,
    );
    expect(
      detector.addSample(
        x: 0,
        y: 17,
        z: 0,
        timestamp: base.add(const Duration(milliseconds: 220)),
      ),
      isTrue,
    );
  });

  test('ignores repeated peaks during cooldown', () {
    final detector = ShakeResetController();
    final base = DateTime(2026, 3, 17, 9);

    expect(
      detector.addSample(
        x: 16,
        y: 0,
        z: 0,
        timestamp: base,
      ),
      isFalse,
    );
    expect(
      detector.addSample(
        x: 0,
        y: 16,
        z: 0,
        timestamp: base.add(const Duration(milliseconds: 240)),
      ),
      isTrue,
    );
    expect(
      detector.addSample(
        x: 18,
        y: 0,
        z: 0,
        timestamp: base.add(const Duration(milliseconds: 360)),
      ),
      isFalse,
    );
  });
}
