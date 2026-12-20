import 'package:flutter/material.dart';

import 'ui_mode.dart';

/// One value-bubble treatment for both exact locks and dynamic ranges,
/// adapted seamlessly for Original, iOS Liquid Glass, and Miku Depth modes.
SliderThemeData rodinSliderTheme({
  required Color accent,
  required Color outline,
  RodinUiMode uiMode = RodinUiMode.original,
  double sharpness = 0.0,
}) {
  final effectiveAccent = switch (uiMode) {
    RodinUiMode.original => accent,
    RodinUiMode.iosLiquidGlass => const Color(0xFF0A84FF),
    RodinUiMode.mikuDepth => const Color(0xFF39C5BB),
  };

  final trackHeight = uiMode == RodinUiMode.iosLiquidGlass
      ? (5.0 + sharpness * 3.0).clamp(4.0, 9.0)
      : 4.0;

  final thumbRadius = uiMode == RodinUiMode.iosLiquidGlass ? 13.0 : 10.0;

  return SliderThemeData(
    activeTrackColor: effectiveAccent,
    thumbColor: uiMode == RodinUiMode.iosLiquidGlass ? Colors.white : effectiveAccent,
    inactiveTrackColor: outline.withValues(alpha: uiMode == RodinUiMode.iosLiquidGlass ? 0.32 : 0.50),
    overlayColor: effectiveAccent.withValues(alpha: 0.14),
    valueIndicatorColor: effectiveAccent,
    trackHeight: trackHeight,
    thumbShape: RoundSliderThumbShape(
      enabledThumbRadius: thumbRadius,
      elevation: uiMode == RodinUiMode.iosLiquidGlass ? 5.0 : 2.0,
    ),
    valueIndicatorShape: const DropSliderValueIndicatorShape(),
    rangeValueIndicatorShape: const DropRangeSliderValueIndicatorShape(),
  );
}
