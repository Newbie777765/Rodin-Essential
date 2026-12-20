import 'package:flutter/material.dart';

/// Three switchable UI modes for Rodin Essential.
/// [RodinUiMode.original] is always the default.
enum RodinUiMode {
  original('original', 'Original', 'Stock Rodin Aurora surface & layout'),
  iosLiquidGlass('ios_liquid_glass', 'iOS Liquid Glass', 'Translucent glass pills, specular rims & sharp sliders'),
  mikuDepth('miku_depth', 'Miku Depth', 'Hatsune Miku depth cutouts, teal accents & clean cards');

  const RodinUiMode(this.id, this.label, this.subtitle);

  final String id;
  final String label;
  final String subtitle;

  static RodinUiMode fromId(String? raw) {
    for (final mode in RodinUiMode.values) {
      if (mode.id == raw) return mode;
    }
    return RodinUiMode.original;
  }
}

class RodinUiModeController extends ChangeNotifier {
  RodinUiModeController({RodinUiMode initialMode = RodinUiMode.original})
      : _mode = initialMode;

  RodinUiMode _mode;
  RodinUiMode _previousMode = RodinUiMode.original;
  int _transitionGeneration = 0;

  RodinUiMode get mode => _mode;
  RodinUiMode get previousMode => _previousMode;
  int get transitionGeneration => _transitionGeneration;

  void setMode(RodinUiMode next) {
    if (next == _mode) return;
    _previousMode = _mode;
    _mode = next;
    _transitionGeneration++;
    notifyListeners();
  }
}

class RodinUiModeScope extends InheritedNotifier<RodinUiModeController> {
  const RodinUiModeScope({
    super.key,
    required RodinUiModeController controller,
    required super.child,
  }) : super(notifier: controller);

  static RodinUiModeController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<RodinUiModeScope>();
    assert(scope != null, 'No RodinUiModeScope found in widget tree');
    return scope!.notifier!;
  }

  static RodinUiMode modeOf(BuildContext context) => of(context).mode;
}
