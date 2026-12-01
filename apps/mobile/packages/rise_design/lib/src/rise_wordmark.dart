import 'package:flutter/material.dart';

import 'theme.dart';
import 'tokens.g.dart';

/// The Rise app mark: yellow rounded square with the geometric R and "ise".
/// Drawn from contracts/tokens/logo/rise-mark.svg (provisional trace of the brand files).
class RiseMark extends StatelessWidget {
  const RiseMark({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Rise',
      image: true,
      child: CustomPaint(size: Size.square(size), painter: const _RiseMarkPainter()),
    );
  }
}

class _RiseMarkPainter extends CustomPainter {
  const _RiseMarkPainter();

  static const double _box = 516;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / _box);
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(0, 0, _box, _box), const Radius.circular(72)),
      Paint()..color = RiseColors.brandPrimary,
    );
    final ink = Paint()..color = RiseColors.brandInk;
    final bowl = Path()
      ..moveTo(51, 175)
      ..lineTo(131, 175)
      ..arcToPoint(const Offset(131, 272), radius: const Radius.circular(48.5))
      ..lineTo(98, 272)
      ..lineTo(160, 210)
      ..lineTo(51, 210)
      ..close();
    final leg = Path()
      ..moveTo(51, 272)
      ..lineTo(98, 272)
      ..lineTo(178, 335)
      ..lineTo(51, 335)
      ..close();
    canvas.drawPath(bowl, ink);
    canvas.drawPath(leg, ink);
    canvas.drawCircle(const Offset(211, 192), 17, ink);
    canvas.drawRect(const Rect.fromLTWH(198, 224, 26, 111), ink);
    final se = TextPainter(
      text: const TextSpan(
        text: 'se',
        style: TextStyle(
          fontFamily: riseFontFamily,
          package: RiseTheme.fontPackage,
          fontSize: 152,
          fontWeight: FontWeight.w600,
          letterSpacing: -4,
          color: RiseColors.brandInk,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final baseline = se.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    se.paint(canvas, Offset(238, 335 - baseline));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// The brand pattern: thin concentric rounded squares (Estacionário/PATTERN).
/// Used only on the first sign-in screen of each app (visual-language §1).
class RisePattern extends StatelessWidget {
  const RisePattern({super.key, this.color = RiseColors.brandPattern, this.background = RiseColors.brandInk, this.child});

  final Color color;
  final Color background;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      excluding: child == null,
      child: ClipRect(
        child: CustomPaint(
          painter: _PatternPainter(color: color, background: background),
          child: child ?? const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _PatternPainter extends CustomPainter {
  const _PatternPainter({required this.color, required this.background});

  final Color color;
  final Color background;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = background);
    final centre = size.center(Offset.zero);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = color;
    final reach = size.longestSide;
    const step = 14.0;
    for (var i = 0; i * step < reach; i++) {
      final half = 56 + i * step;
      final rect = Rect.fromCenter(center: centre, width: half * 2, height: half * 1.7);
      // Lines fade towards the edges like the printed pattern.
      final fade = (1 - i * step / reach).clamp(0.15, 1.0);
      stroke.color = color.withValues(alpha: fade);
      canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(24 + i * 2.2)), stroke);
    }
  }

  @override
  bool shouldRepaint(covariant _PatternPainter old) => old.color != color || old.background != background;
}
