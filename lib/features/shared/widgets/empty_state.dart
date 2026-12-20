import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:camel_market/util/constants/app_colors.dart';
import 'package:camel_market/util/theme/font_manager.dart';

/// What a list shows when it has nothing: an icon in a soft circle with
/// waves spreading from it, a title and an optional hint, centred.
///
/// It fades and rises in when it appears, then the icon floats gently.
/// [compact] is for sections inside a page (home rows, shop tabs); the full
/// size is for a screen whose list is empty.
///
/// Inside a [CustomScrollView] put it in
/// `SliverFillRemaining(hasScrollBody: false, child: EmptyState(...))`, so it
/// sits in the middle of the space left.
class EmptyState extends StatefulWidget {
  const EmptyState({
    super.key,
    required this.title,
    this.icon = Icons.inbox_outlined,
    this.message,
    this.compact = false,
  });

  final String title;
  final IconData icon;
  final String? message;
  final bool compact;

  @override
  State<EmptyState> createState() => _EmptyStateState();
}

class _EmptyStateState extends State<EmptyState> with TickerProviderStateMixin {
  /// The entrance: fade, rise and grow.
  late final AnimationController _enter = AnimationController(
    duration: const Duration(milliseconds: 700),
    vsync: this,
  )..forward();

  /// The loop: waves and the floating icon.
  late final AnimationController _loop = AnimationController(
    duration: const Duration(milliseconds: 2600),
    vsync: this,
  )..repeat();

  @override
  void dispose() {
    _enter.dispose();
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final compact = widget.compact;
    final circle = compact ? 68.0 : 112.0;
    final iconSize = compact ? 30.0 : 50.0;
    // Room for the waves around the circle.
    final area = circle * 1.6;

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(
          dimension: area,
          child: AnimatedBuilder(
            animation: _loop,
            builder: (context, child) {
              final t = _loop.value;
              final float = math.sin(t * 2 * math.pi) * (compact ? 3 : 6);
              return CustomPaint(
                painter: _WavesPainter(
                  progress: t,
                  radius: circle / 2,
                  color: AppColors.primary,
                ),
                child: Center(
                  child: Transform.translate(
                    offset: Offset(0, float),
                    child: child,
                  ),
                ),
              );
            },
            child: Container(
              width: circle,
              height: circle,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.primary.withValues(alpha: 0.10),
                    AppColors.primary.withValues(alpha: 0.04),
                  ],
                ),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.12),
                ),
              ),
              child: Icon(
                widget.icon,
                size: iconSize,
                color: AppColors.primary,
              ),
            ),
          ),
        ),
        SizedBox(height: compact ? 4 : 10),
        Text(
          widget.title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: FontConstants.fontFamily,
            fontSize: compact ? 14 : 18,
            fontWeight: FontWeight.w800,
            color: AppColors.black,
          ),
        ),
        if ((widget.message ?? '').trim().isNotEmpty) ...[
          SizedBox(height: compact ? 4 : 8),
          Text(
            widget.message!,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: FontConstants.fontFamily,
              fontSize: compact ? 12 : 14,
              height: 1.5,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 32,
          vertical: compact ? 8 : 24,
        ),
        child: AnimatedBuilder(
          animation: _enter,
          builder: (context, child) {
            final t = Curves.easeOutCubic.transform(_enter.value);
            final pop = Curves.easeOutBack.transform(_enter.value);
            return Opacity(
              opacity: t,
              child: Transform.translate(
                offset: Offset(0, 24 * (1 - t)),
                child: Transform.scale(scale: 0.9 + 0.1 * pop, child: child),
              ),
            );
          },
          child: content,
        ),
      ),
    );
  }
}

/// Two rings that grow out of the circle and fade, half a loop apart.
class _WavesPainter extends CustomPainter {
  _WavesPainter({
    required this.progress,
    required this.radius,
    required this.color,
  });

  final double progress;
  final double radius;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    for (final shift in const [0.0, 0.5]) {
      final t = (progress + shift) % 1.0;
      final paint =
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = color.withValues(alpha: 0.18 * (1 - t));
      canvas.drawCircle(center, radius * (1 + 0.28 * t), paint);
    }
  }

  @override
  bool shouldRepaint(_WavesPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
