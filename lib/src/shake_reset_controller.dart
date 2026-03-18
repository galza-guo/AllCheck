import 'dart:async';
import 'dart:collection';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:sensors_plus/sensors_plus.dart';

export 'models/app_settings.dart' show HiddenResetMode;

class ShakeResetController {
  ShakeResetController({
    this.threshold = 14.0,
    this.requiredPeaks = 2,
    this.window = const Duration(milliseconds: 540),
    this.minimumPeakGap = const Duration(milliseconds: 120),
    this.cooldown = const Duration(milliseconds: 1800),
  });

  final double threshold;
  final int requiredPeaks;
  final Duration window;
  final Duration minimumPeakGap;
  final Duration cooldown;

  final Queue<DateTime> _peakTimes = Queue<DateTime>();
  DateTime? _lastPeakAt;
  DateTime? _lastTriggerAt;

  bool addSample({
    required double x,
    required double y,
    required double z,
    DateTime? timestamp,
  }) {
    final now = timestamp ?? DateTime.now();
    if (_lastTriggerAt != null &&
        now.difference(_lastTriggerAt!) < cooldown) {
      return false;
    }

    final magnitude = math.sqrt((x * x) + (y * y) + (z * z));
    if (magnitude < threshold) {
      return false;
    }

    if (_lastPeakAt != null && now.difference(_lastPeakAt!) < minimumPeakGap) {
      return false;
    }

    _lastPeakAt = now;
    _peakTimes.addLast(now);

    while (_peakTimes.isNotEmpty && now.difference(_peakTimes.first) > window) {
      _peakTimes.removeFirst();
    }

    if (_peakTimes.length < requiredPeaks) {
      return false;
    }

    _peakTimes.clear();
    _lastTriggerAt = now;
    return true;
  }
}

bool platformSupportsShakeDetection() {
  if (kIsWeb) {
    return false;
  }

  return switch (defaultTargetPlatform) {
    TargetPlatform.android || TargetPlatform.iOS => true,
    _ => false,
  };
}

Stream<void> createShakeResetStream({
  ShakeResetController? detector,
}) {
  final resolvedDetector = detector ?? ShakeResetController();

  return userAccelerometerEventStream(
    samplingPeriod: SensorInterval.gameInterval,
  ).transform(
    StreamTransformer<UserAccelerometerEvent, void>.fromHandlers(
      handleData: (event, sink) {
        final shouldTrigger = resolvedDetector.addSample(
          x: event.x,
          y: event.y,
          z: event.z,
        );
        if (shouldTrigger) {
          sink.add(null);
        }
      },
      handleError: (error, stackTrace, sink) {
        sink.addError(error, stackTrace);
      },
    ),
  );
}
