import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'ui_mode.dart';

/// Option list widget allowing the user to switch between:
/// 1. Original (default)
/// 2. iOS Liquid Glass
/// 3. Miku Depth
class RodinUiModeOptionList extends StatelessWidget {
  const RodinUiModeOptionList({
    super.key,
    required this.currentMode,
    required this.onSelect,
    this.compact = false,
  });

  final RodinUiMode currentMode;
  final ValueChanged<RodinUiMode> onSelect;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(Icons.auto_awesome_mosaic_rounded, size: 18, color: colors.primary),
            const SizedBox(width: 8),
            Text(
              'UI Appearance',
              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const Spacer(),
            Text(
              'Default: Original',
              style: theme.textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
        ),
        const SizedBox(height: 10),
        for (int i = 0; i < RodinUiMode.values.length; i++) ...[
          _UiModeOptionTile(
            mode: RodinUiMode.values[i],
            selected: RodinUiMode.values[i] == currentMode,
            compact: compact,
            onTap: () {
              HapticFeedback.selectionClick();
              onSelect(RodinUiMode.values[i]);
            },
          ),
          if (i < RodinUiMode.values.length - 1) const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _UiModeOptionTile extends StatelessWidget {
  const _UiModeOptionTile({
    required this.mode,
    required this.selected,
    required this.compact,
    required this.onTap,
  });

  final RodinUiMode mode;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isGlass = mode == RodinUiMode.iosLiquidGlass;
    final isMiku = mode == RodinUiMode.mikuDepth;

    final accent = isMiku
        ? const Color(0xFF39C5BB)
        : isGlass
            ? const Color(0xFF0A84FF)
            : colors.primary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.symmetric(
            horizontal: 14,
            vertical: compact ? 10 : 12,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: selected
                ? accent.withValues(alpha: 0.12)
                : colors.surfaceContainerHighest.withValues(alpha: 0.45),
            border: Border.all(
              color: selected ? accent : colors.outlineVariant.withValues(alpha: 0.5),
              width: selected ? 1.8 : 1.0,
            ),
            boxShadow: selected && isGlass
                ? [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.16),
                      blurRadius: 16,
                      spreadRadius: -2,
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              _ModeSwatch(mode: mode, accent: accent, selected: selected),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          mode.label,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (mode == RodinUiMode.original) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(
                              color: colors.secondaryContainer,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'DEFAULT',
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: colors.onSecondaryContainer,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (!compact) ...[
                      const SizedBox(height: 2),
                      Text(
                        mode.subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: selected
                    ? Icon(Icons.check_circle_rounded, key: const ValueKey('on'), color: accent)
                    : Icon(
                        Icons.radio_button_unchecked_rounded,
                        key: const ValueKey('off'),
                        color: colors.onSurfaceVariant,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeSwatch extends StatelessWidget {
  const _ModeSwatch({
    required this.mode,
    required this.accent,
    required this.selected,
  });

  final RodinUiMode mode;
  final Color accent;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final Widget inner;
    if (mode == RodinUiMode.mikuDepth) {
      inner = ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Image.asset(
          'assets/miku/miku_peeking.png',
          fit: BoxFit.cover,
        ),
      );
    } else if (mode == RodinUiMode.iosLiquidGlass) {
      inner = Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF64D2FF), Color(0xFF0A84FF), Color(0xFFBF5AF2)],
          ),
        ),
        child: const Icon(Icons.blur_on_rounded, color: Colors.white, size: 20),
      );
    } else {
      inner = Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [accent, accent.withValues(alpha: 0.55)],
          ),
        ),
        child: const Icon(Icons.grid_view_rounded, color: Colors.white, size: 19),
      );
    }

    return AnimatedScale(
      scale: selected ? 1.06 : 1.0,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutBack,
      child: SizedBox(width: 42, height: 42, child: inner),
    );
  }
}

/// Flawless morphed UI transition wrapper:
/// - Liquid-ripple / radial morph mask
/// - Subtle refractive blur + scale settle
/// - Non-blocking depth overlays for iOS Liquid Glass & Miku Depth
class RodinUiMorphTransition extends StatefulWidget {
  const RodinUiMorphTransition({
    super.key,
    required this.mode,
    required this.generation,
    required this.child,
  });

  final RodinUiMode mode;
  final int generation;
  final Widget child;

  @override
  State<RodinUiMorphTransition> createState() => _RodinUiMorphTransitionState();
}

class _RodinUiMorphTransitionState extends State<RodinUiMorphTransition>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
      value: 1.0,
    );
  }

  @override
  void didUpdateWidget(covariant RodinUiMorphTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.generation != widget.generation) {
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = Curves.easeInOutCubicEmphasized.transform(_controller.value);
        final morphing = _controller.isAnimating;
        final sigma = morphing ? (math.sin(t * math.pi) * 8.0) : 0.0;
        final scale = morphing ? (1.0 - math.sin(t * math.pi) * 0.024) : 1.0;

        Widget content = Transform.scale(
          scale: scale,
          child: child,
        );

        if (sigma > 0.1) {
          content = ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
            child: content,
          );
        }

        return Stack(
          fit: StackFit.expand,
          children: [
            content,
            if (widget.mode == RodinUiMode.iosLiquidGlass)
              const IgnorePointer(child: _LiquidGlassAmbientLayer()),
            if (widget.mode == RodinUiMode.mikuDepth)
              const IgnorePointer(child: _MikuDepthOverlayLayer()),
            if (morphing)
              IgnorePointer(
                child: CustomPaint(
                  painter: _MorphWavePainter(
                    progress: t,
                    mode: widget.mode,
                  ),
                ),
              ),
          ],
        );
      },
      child: widget.child,
    );
  }
}

class _LiquidGlassAmbientLayer extends StatelessWidget {
  const _LiquidGlassAmbientLayer();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(-0.55, -0.75),
          radius: 1.25,
          colors: [
            const Color(0xFF64D2FF).withValues(alpha: 0.14),
            const Color(0xFF0A84FF).withValues(alpha: 0.06),
            Colors.transparent,
          ],
        ),
      ),
    );
  }
}

/// Natural depth-effect Miku cutouts (background-removed PNGs) layered
/// behind translucent surfaces or peeking naturally at edges.
class _MikuDepthOverlayLayer extends StatelessWidget {
  const _MikuDepthOverlayLayer();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        return Stack(
          children: [
            // Soft Miku teal atmospheric wash
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color(0xFF39C5BB).withValues(alpha: 0.12),
                      Colors.transparent,
                      const Color(0xFF39C5BB).withValues(alpha: 0.08),
                    ],
                  ),
                ),
              ),
            ),
            // Depth cutout 1: Top-right peeking Miku behind header glass
            Positioned(
              top: 12,
              right: -18,
              width: math.min(148.0, w * 0.36),
              child: Opacity(
                opacity: 0.28,
                child: Image.asset(
                  'assets/miku/miku_peace.png',
                  fit: BoxFit.contain,
                ),
              ),
            ),
            // Depth cutout 2: Subtle sitting Miku anchored near lower-left edge
            Positioned(
              bottom: math.max(76.0, h * 0.11),
              left: -26,
              width: math.min(132.0, w * 0.32),
              child: Opacity(
                opacity: 0.20,
                child: Image.asset(
                  'assets/miku/miku_sitting.png',
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _MorphWavePainter extends CustomPainter {
  const _MorphWavePainter({
    required this.progress,
    required this.mode,
  });

  final double progress;
  final RodinUiMode mode;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.48);
    final maxRadius = size.longestSide * 0.85;
    final radius = maxRadius * progress;
    final color = switch (mode) {
      RodinUiMode.original => const Color(0xFF5B8DEF),
      RodinUiMode.iosLiquidGlass => const Color(0xFF38BDF8),
      RodinUiMode.mikuDepth => const Color(0xFF39C5BB),
    };

    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = (1.0 - progress) * 28.0
      ..color = color.withValues(alpha: (1.0 - progress) * 0.35);
    canvas.drawCircle(center, radius, ringPaint);
  }

  @override
  bool shouldRepaint(covariant _MorphWavePainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.mode != mode;
}
