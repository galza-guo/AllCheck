import 'dart:math' as math;

import 'package:flutter/material.dart';

abstract final class AppLayout {
  static const space8 = 8.0;
  static const space12 = 12.0;
  static const space16 = 16.0;
  static const space20 = 20.0;
  static const gutter = space20;
  static const space24 = 24.0;
  static const space32 = 32.0;

  static const maxContentWidth = 560.0;
  static const maxPageWidth = maxContentWidth + (gutter * 2);

  static const cardRadius = 24.0;
  static const compactRadius = 18.0;
  static const smallRadius = 12.0;
  static const pillRadius = 999.0;
  static const cardPadding = 20.0;

  static const headerHitTarget = 48.0;
  static const headerIconSize = 26.0;
  static const controlOpticalInset = (headerHitTarget - headerIconSize) / 2;
  static const appleBackGlyphCompensation = 7.0;
  static const compactIconSize = 18.0;
  static const primaryActionSize = 56.0;
  static const primaryActionIconSize = 28.0;

  static double contentGuideInset(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return math.max(gutter, (width - maxContentWidth) / 2);
  }

  static double headerControlInset(BuildContext context) {
    return math.max(0, contentGuideInset(context) - controlOpticalInset);
  }
}
